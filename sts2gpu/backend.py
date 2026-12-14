"""Header-free NVRTC -> CUDA driver launch. No nvcc, MSVC, CuPy or host tensor staging."""
import ctypes as ct
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

import torch


P, I, U, S = ct.c_void_p, ct.c_int, ct.c_uint, ct.c_size_t


def nvrtc_library():
    libdir = Path(torch.__file__).parent / "lib"
    if os.name == "nt":
        for lib in sorted(libdir.glob("nvrtc64_*.dll")):
            if ".alt." not in lib.name:
                return ct.CDLL(str(lib))
    else:
        major = torch.version.cuda.split(".")[0]
        for folder in (f"cu{major}", "cuda_nvrtc"):
            for lib in (libdir.parent.parent / "nvidia" / folder / "lib").glob(f"libnvrtc.so.{major}*"):
                return ct.CDLL(str(lib))
        for lib in ("libnvrtc.so", "libnvrtc.so.13", "libnvrtc.so.12"):
            try:
                return ct.CDLL(lib)
            except OSError:
                pass
    raise RuntimeError("NVRTC unavailable. Use a CUDA-enabled PyTorch distribution with NVRTC.")


def compile_ptx(arch, source):
    lib = nvrtc_library()
    program = P()

    def check(rc):
        if rc:
            raise RuntimeError(f"NVRTC error {rc}")

    check(lib.nvrtcCreateProgram(ct.byref(program), source.encode(), b"combat.cu", 0, None, None))
    try:
        opts = (ct.c_char_p * 3)(b"--std=c++17", f"--gpu-architecture=compute_{arch}".encode(),
                                 b"--generate-line-info")
        rc = lib.nvrtcCompileProgram(program, len(opts), opts)
        size = S()
        if rc:
            check(lib.nvrtcGetProgramLogSize(program, ct.byref(size)))
            log = ct.create_string_buffer(size.value)
            check(lib.nvrtcGetProgramLog(program, log))
            raise RuntimeError(log.value.decode(errors="replace"))
        check(lib.nvrtcGetPTXSize(program, ct.byref(size)))
        data = ct.create_string_buffer(size.value)
        check(lib.nvrtcGetPTX(program, data))
        return data
    finally:
        lib.nvrtcDestroyProgram(ct.byref(program))


def _compile_cached(arch, source):
    """Reuse NVRTC output in an explicitly designated private build directory."""
    target = os.environ.get("STS2_NVRTC_CACHE")
    if not target or source is None:
        return compile_ptx(arch, source)
    directory = Path(target)
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    version = (arch, torch.version.cuda, torch.__version__, "c++17-line-info")
    key = hashlib.sha256((repr(version)+source).encode()).hexdigest()
    path = directory / (key+".ptx")
    if path.is_file():
        blob = path.read_bytes()
        if len(blob)>32 and hashlib.sha256(blob[32:]).digest()==blob[:32]:
            return ct.create_string_buffer(blob[32:])
    result = compile_ptx(arch, source)
    temp = path.with_suffix(f".{os.getpid()}.tmp")
    temp.write_bytes(hashlib.sha256(result.raw).digest()+result.raw)
    temp.replace(path)
    return result


def _module_image(arch, source):
    """Optionally persist the assembled kernel, avoiding repeated large PTX JITs."""
    ptx = _compile_cached(arch, source)
    target = os.environ.get("STS2_CUBIN_CACHE")
    if not target or source is None:
        return ptx
    assembler = shutil.which("ptxas")
    if not assembler:
        raise FileNotFoundError("STS2_CUBIN_CACHE requires ptxas on PATH")
    directory = Path(target)
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    flag = f"-arch=sm_{arch}"
    version = subprocess.check_output([assembler, "--version"])
    # ctypes adds an extra terminator when reloading a byte string.
    payload = ptx.raw.rstrip(b"\0") + b"\n"
    key = hashlib.sha256(flag.encode() + version + payload).hexdigest()
    path = directory / (key+".cubin")
    if path.is_file():
        data = path.read_bytes()
        if data[32:36] == b"\x7fELF" and hashlib.sha256(data[32:]).digest() == data[:32]:
            return ct.create_string_buffer(data[32:])
    with tempfile.TemporaryDirectory(dir=directory) as tmp:
        src, binary = Path(tmp)/"kernel.ptx", Path(tmp)/"kernel.cubin"
        src.write_bytes(payload)
        subprocess.run([assembler, flag, str(src), "-o", str(binary)], check=True)
        image = binary.read_bytes()
        if not image.startswith(b"\x7fELF"):
            raise RuntimeError("Invalid ptxas output")
        binary.write_bytes(hashlib.sha256(image).digest()+image)
        binary.replace(path)
    return ct.create_string_buffer(image)


class Kernel:
    def __init__(self, device, source, names):
        self.driver = ct.CDLL("nvcuda.dll" if os.name == "nt" else "libcuda.so.1")
        self.module = P()
        if "run_step" in names or "guide_step" in names:
            # Large translated hook chains require more than the default
            # thread stack. Apply once per context before any campaign launch.
            stack = S()
            self.check(self.driver.cuCtxGetLimit(ct.byref(stack), 0))
            if stack.value < 32768:
                self.check(self.driver.cuCtxSetLimit(0, S(32768)))
        major, minor = torch.cuda.get_device_capability(device)
        ptx = _module_image(major * 10 + minor, source)
        self.check(self.driver.cuModuleLoadData(ct.byref(self.module), ptx))
        self.fn = {}
        for name in names:
            handle = P()
            self.check(self.driver.cuModuleGetFunction(ct.byref(handle), self.module, name.encode()))
            self.fn[name] = handle
        self.launch = self.driver.cuLaunchKernel
        self.launch.argtypes = [P, U, U, U, U, U, U, U, P, P, P]

    def check(self, code):
        if code:
            msg = ct.c_char_p()
            self.driver.cuGetErrorString(code, ct.byref(msg))
            raise RuntimeError(f"CUDA driver error {code}: {msg.value!r}")

    def __call__(self, n, stream, args, name):
        argv = (P * len(args))(*(ct.addressof(x) for x in args))
        self.check(self.launch(self.fn[name], (n + 127) // 128, 1, 1, 128, 1, 1, 0,
                               stream.cuda_stream, argv, None))
