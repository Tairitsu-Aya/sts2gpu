# NativeRunEnv · 接口速查 / API

[中文](../README.md) · [English](../README.en.md) · [Python source](../sts2gpu/native.py)

## 创建环境 / Construction

```python
from sts2gpu import NativeRunEnv

env = NativeRunEnv(256, seed=42, character="all", ascension=10,
                   autoreset=True, max_steps=4096, strict=True)
features, legal_bits = env.reset(seed=42)
```

每行独立推进。第 `i` 行初始种子为 `seed + i`。同一环境的构造、运行和恢复应使用同一 CUDA 流。默认角色为 `Ironclad`。用 `character="all"` 混合六个角色，也可以从 `sts2gpu.ROLES` 选择一个。

Each row starts at `seed + i`. Use the same CUDA stream for the lifetime of the environment. The constructor resets automatically. Set `autoreset=False` to freeze completed runs. For isolated combat, pass a supported `encounter` instead of using the default campaign start.

| Parameter | Default | Meaning |
| --- | --- | --- |
| `num_envs` | required | Number of independent runs, B |
| `character` | `"Ironclad"` | Ironclad, Silent, Defect, Regent, Necrobinder, Fool or `"all"` |
| `ascension` | `0` | Integer from 0 to 10 |
| `seed` | `0` | Unsigned 64-bit initial seed |
| `max_steps` | `4096` | Per-run decision limit |
| `strict` | `True` | Use the strict content pool |
| `ruleset` | `"sts2-sim-0.115.0.0"` | Pinned reference behavior. The experimental `"interactive"` option changes Guards and Royalties |
| `device` | `"cuda"` | CUDA device for all state and action tensors |

## 动作与结果 / Actions and results

`step(actions)` 接收同一设备上的连续 `int64[B]` 张量。动作值为 0–63，实际含义取决于当前决策。非战斗菜单、牌堆和目标选择可能需要多个步骤。只需要随机推进时，用 `env.random_step()` 可以省去显式构造掩码。

| Tensor | Shape | Meaning |
| --- | --- | --- |
| `env.features` | B × 96 | Public float32 features. Some slots change meaning by phase |
| `env.legal` | B | Packed int64 masks. Bit 63 is a real action, so a negative value can be valid |
| `env.action_mask()` | B × 64 | Unpacked Boolean mask |
| `step.reward` | B | Per-transition shaped reward |
| `step.outcome` | B | 0 active, 1 win, −1 loss. Use the truncation flag for other stops |
| `step.terminated`, `step.truncated`, `step.invalid` | B each | Distinct flags for outcome, interrupted run and rejected input |
| `step.act`, `step.floor`, `step.steps`, `step.hp` | B each | Run diagnostics for the transition |

The simulator reuses output buffers. Call `clone()` or `copy_()` before another step if you need to keep a value. With automatic reset, the features and legal actions on a completed row describe its next start. Use `env.truncation_report()` to inspect a limit, capacity problem or unsupported rule. It returns diagnostic state, which must stay out of policy inputs.

特征编码以 [Route::features](../sts2gpu/route.cuh) 和 [Campaign::observe](../sts2gpu/native.cuh) 为准。快照由 `env.snapshot()` 生成，用 `env.restore(snapshot)` 恢复。快照包含隐藏牌序及随机状态，只应恢复同配置的可信快照。参见[回放示例](../examples/replay.py)。

## Cache

NVRTC compiles the kernels when the environment is first used. For repeated processes, configure a private, writable cache before starting Python.

```bash
export STS2_NVRTC_CACHE="$HOME/.cache/sts2gpu/ptx"
# Optional, only with a compatible ptxas on PATH
export STS2_CUBIN_CACHE="$HOME/.cache/sts2gpu/cubin"
```

只安装了带 NVRTC 的 CUDA 版 PyTorch、没有 `ptxas` 时，只设置第一项。若出现显存不足，先减少批量并关闭占用显存的其他进程。
