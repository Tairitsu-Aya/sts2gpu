# sts2gpu

**Run parallel Slay the Spire 2 campaigns on one NVIDIA GPU. A PyTorch policy can read observations, choose actions and advance the game without moving each decision through the CPU.**

[简体中文](README.md) · English · [Quick start](#quick-start) · [PyTorch policy](#plug-in-a-pytorch-policy) · [Performance](#performance-and-validation) · [API](docs/api.md) · [Releases](https://github.com/Tairitsu-Aya/sts2gpu/releases/latest)

| Single-GPU throughput | Reference comparison | Campaign coverage |
| :--- | :--- | :--- |
| **4.82 million decisions/s** | **65,536 adversarial battles · 4,026 live runs** | **6 characters · 3 acts · A0–A10** |
| Pre-release A10 stress test on Colab G4 | Step-by-step checks matched pinned sts2-sim with zero state diffs | From starting choices and deck building to bosses |

Throughput numbers come from the pre-release Colab G4 benchmark; rule parity was verified on the current simulation sources against pinned sts2-sim. Use the [timing example](#performance-and-validation) to measure your own GPU.

## Why use sts2gpu?

Imagine testing a card-picking policy across 256 runs. Some rows are playing cards, others are in shops, and a few are choosing their next route. One forward pass scores the entire batch. A single `env.step(actions)` moves each run to its own next decision.

| Goal | How it works |
| --- | --- |
| Collect trajectories | Rules, RNG state, observations and legal masks live on the GPU. The inner loop needs one policy call and one environment call per batch, with no per-run CPU transfers. |
| Compare builds or tactics | Snapshot before a reward, purchase or combat decision. Restore the same deck and RNG state to try another action without replaying earlier floors. |
| Evaluate a complete policy | Routing, events, rest sites, potions and combat share campaign state. Finished rows reset individually, so other runs can continue without waiting for the longest game. |
| Reproduce a failure | Replay a seed and its action sequence. Separate flags for completion, invalid input and truncation help isolate the first unexpected decision. |

## Quick start

Use **Python 3.10+, an NVIDIA GPU and PyTorch 2.2+ with CUDA and NVRTC**. First [install PyTorch for your driver](https://pytorch.org/get-started/locally/). You can run without the game client, .NET or a separate `nvcc` installation. The first kernel compilation can take several minutes. [Enable caching](docs/api.md#cache) for repeated launches.

### Install the wheel and run 256 A10 campaigns

```bash
python -m pip install https://github.com/Tairitsu-Aya/sts2gpu/releases/download/v0.1.1/sts2gpu-0.1.1-py3-none-any.whl
python -m sts2gpu.check_native --envs 256 --character all --ascension 10 --seed 42 --out runs/a10.json
```

The built-in policy runs each campaign until it ends or hits the step limit. Open `runs/a10.json`. Under `by_role`, look for wins and the number of runs reaching Acts 2 and 3. Check `fault_count` for truncations. The `example` field contains a replayable action sequence. To focus on one character, replace `--character all` with `--character Silent`.

### Run the examples from source

```bash
git clone https://github.com/Tairitsu-Aya/sts2gpu.git
cd sts2gpu
python -m pip install -e .
python examples/rollout.py --envs 256 --steps 512 --ascension 10
python examples/replay.py
```

[rollout.py](examples/rollout.py) samples legal actions across 256 rows for 512 steps, or **131,072 attempted decisions**. [replay.py](examples/replay.py) restores 16 runs, replays 32 steps and compares every result field.

## Plug in a PyTorch policy

Each row exposes **96 public features** and **64 action slots**. IDs depend on the current menu. Apply `action_mask()` before selecting an action. The loop below uses an untrained linear layer so you can run it immediately. Replace `policy` with your own model.

```python
import torch
from sts2gpu import NativeRunEnv

env = NativeRunEnv(256, character="all", ascension=10, seed=42)
policy = torch.nn.Linear(96, 64).to(env.device).eval()
counts = torch.zeros(4, dtype=torch.int64, device=env.device)

with torch.inference_mode():
    for _ in range(512):
        logits = policy(env.features)                    # [256, 96] -> [256, 64]
        legal = env.action_mask()                        # [256, 64], bool
        actions = logits.masked_fill(~legal, -torch.inf).argmax(dim=1)
        step = env.step(actions)                         # [256], int64 actions
        counts += torch.stack([(step.outcome == 1).sum(), (step.outcome == -1).sum(),
                               step.truncated.sum(), step.invalid.sum()])

print("wins, losses, truncations, invalid =", counts.tolist())
```

- **Store observations before stepping.** The environment reuses buffers. To retain the current state, call `env.features.clone()` or copy into a preallocated tensor before `step()`.
- **Handle terminal rows.** With automatic reset, `step.outcome` describes the completed run while `step.features` already contains the next initial observation. Set `autoreset=False` to freeze finished runs.
- **Avoid synchronization in the loop.** The example keeps counters on the GPU and calls `.tolist()` once at the end. Reading scalar values, copying tensors to the CPU or printing them every step can stall the host.

## Try two actions from the same position

This snippet tries up to two legal opening actions independently and reports HP and the next available moves. Move `snapshot()` to any decision point to branch there.

```python
from sts2gpu import NativeRunEnv

env = NativeRunEnv(1, character="Silent", seed=42, autoreset=False)
start = env.snapshot()
choices = env.action_mask()[0].nonzero().flatten()

for action in choices[:2]:
    env.restore(start)
    step = env.step(action.reshape(1))
    next_moves = env.action_mask()[0].nonzero().flatten().tolist()
    print("action", action.item(), "HP", step.hp.item(), "next moves", next_moves)
```

Snapshots contain hidden draw order and RNG state. Use them for search and debugging. Feed only the public features and legal mask to your policy.

## Performance and validation

In an earlier Colab G4 benchmark on one **NVIDIA RTX PRO 6000 Blackwell Server Edition**, 786,432 strict A10 starts processed 121,930,408 decisions in 25.288 seconds, averaging **4.82 million decisions/s**. Timing included fixed-policy action selection, simulation and state collection, and excluded initialization, first compilation and neural network training; the batch recorded zero invalid actions, zero structural errors and 13 timeouts. This update focuses on rule fixes and parity while further GPU throughput optimization is ongoing.

<details>
<summary><strong>Measure your own GPU</strong> · Change the batch size to compare throughput</summary>

This example warms up the kernels and synchronizes CUDA before and after measurement. It subtracts rejected actions and reports truncations separately. It samples random legal actions, so its workload differs from the fixed-policy stress test above.

```python
import time
import torch
from sts2gpu import NativeRunEnv

batch, steps = 8192, 512
env = NativeRunEnv(batch, character="all", ascension=10, seed=42)
for _ in range(32):
    env.random_step()

env.reset(seed=42)
stats = torch.zeros(2, dtype=torch.int64, device=env.device)
torch.cuda.synchronize(env.device)
start = time.perf_counter()
for _ in range(steps):
    step = env.random_step()
    stats += torch.stack([step.invalid.sum(), step.truncated.sum()])
torch.cuda.synchronize(env.device)
seconds = time.perf_counter() - start

invalid, truncated = stats.tolist()
print(torch.cuda.get_device_name(env.device))
print(f"{(batch * steps - invalid) / seconds:,.0f} decisions/s")
print(f"invalid={invalid}, truncated={truncated}")
```

</details>

Rule parity was checked against [iRyougi/sts2-sim v0.115.0.0](https://github.com/iRyougi/sts2-sim/tree/b761177e0d8b78b850922df14f07a290c945295b) for standard solo A0–A10 runs:

- **Adversarial and unit checks**: 512 combat edge-case scenarios across 128 seeds (65,536 battles) and 51 relic, deck and route scenarios across 128 seeds (6,528 checks) all matched C# step by step, alongside 212 passing unit tests.
- **Campaign matrix**: Across a 27-cohort campaign matrix (8,160 runs, 1.46M steps, 194M state checks), all 13 live rerun and unseen blind cohorts matched **4,026 / 4,026** with zero state diffs or unmapped actions (including a 330-run unseen blind holdout, plus a separate 66-run cross-character blind check matching 66 / 66); the 14 archived locked-action cohorts also had zero state errors or unmapped actions, with only older recorded actions that became illegal after fixing rule bugs.

Scope is limited to standard solo A0–A10 within the documented pile and deck limits and excludes multiplayer, mods and the commercial client. The distributed source omits separate training kernels and compiles offline with NVRTC for `compute_80` and `compute_120`. See [validation scope](docs/validation.md).

To verify a complete campaign from the source checkout, run the following test. It replays a 594-decision Defect win in a CUDA Graph and checks the final floor, HP, act and outcome.

```bash
python -m unittest tests.test_campaign_native.NativeCampaign.test_native_win_inside_cuda_graph -v
```

## Code map

| Path | Purpose |
| --- | --- |
| [native.py](sts2gpu/native.py) | Construction, action masks, stepping, snapshots and restore |
| [native.cuh](sts2gpu/native.cuh) | CUDA campaign dispatch, observations and terminal handling |
| [route.cuh](sts2gpu/route.cuh) · [combat.cu](sts2gpu/combat.cu) | Campaign decisions and combat resolution |
| [tests/](tests/) | Interface checks, regression cases and an end-to-end winning replay |

## Acknowledgements

Thanks to iRyougi and the [sts2-sim contributors](https://github.com/iRyougi/sts2-sim). The upstream MIT notice is included in [LICENSE.sts2-sim](LICENSE.sts2-sim). This project is unaffiliated with and unendorsed by Mega Crit. It includes no game client, artwork or audio.
