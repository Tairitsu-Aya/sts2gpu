# sts2gpu

**Simulate parallel Slay the Spire 2 campaigns on an NVIDIA GPU with PyTorch.**

[简体中文](README.md) · English · [API](docs/api.md) · [Validation](docs/validation.md) · [Releases](https://github.com/Tairitsu-Aya/sts2gpu/releases/latest)

`sts2gpu` is an unofficial single-player simulator for policy research. Each campaign owns its map, deck, enemies and random streams. One call to `env.step(actions)` can play a card in one run, choose a route in another and collect a reward in a third. CUDA advances the rules without a game client or C# process.

- **Campaigns** cover six characters, three acts and Ascensions 0–10, with combat, Ancients, maps, events, shops, rest sites, treasure and rewards.
- **Batched decisions** expose 96 public features, 64 action slots and a legal action mask for each run.
- **Deterministic replay** lets you reproduce a start from its seed or restore a snapshot to compare branches.

## Quick start

Use Python 3.10+, an NVIDIA GPU with a compatible driver and PyTorch 2.2+ with CUDA and NVRTC. Install a compatible [PyTorch build](https://pytorch.org/get-started/locally/) first. If your environment already has CUDA-enabled PyTorch, start here.

```bash
git clone https://github.com/Tairitsu-Aya/sts2gpu.git
cd sts2gpu
python -m pip install -e .
python examples/rollout.py --envs 256 --steps 512 --ascension 10
```

The [example](examples/rollout.py) samples legal actions and reports wins, losses, truncations and invalid actions. The first compilation may take several minutes. For repeated launches, [enable the compiler cache](docs/api.md#cache).

## Plug in a policy

This example advances 256 runs by one decision each. Replace the random scores with the 64 logits your model computes for each row of `obs`.

```python
import torch
from sts2gpu import NativeRunEnv

env = NativeRunEnv(256, character="all", ascension=10, seed=42)
obs = env.features                         # [256, 96]
mask = env.action_mask()                   # [256, 64]
scores = torch.rand(mask.shape, device=env.device)
actions = scores.masked_fill(~mask, -torch.inf).argmax(dim=1)
step = env.step(actions)

print(step.features.shape, step.invalid.sum().item())
```

Action IDs depend on the active menu. Apply the current mask before selecting an action. With automatic reset enabled, a terminal row reports the completed run's outcome alongside the next run's initial observation. Copy any tensors you need to retain before stepping again.

To explore alternative decisions, start with [examples/replay.py](examples/replay.py). It snapshots a batch, advances 32 steps, restores the snapshot and checks every result field after replaying the same actions.

## Validation

The default rules target [iRyougi/sts2-sim v0.115.0.0](https://github.com/iRyougi/sts2-sim/tree/b761177e0d8b78b850922df14f07a290c945295b). A pre-release Colab G4 comparison matched the recorded observations, random stream counters and final states over 4,092 runs and 836,356 decisions. This distribution uses the same rule sources and has been compiled separately offline.

The comparison covers sampled behavior. It does not establish exhaustive equivalence to the reference or the commercial game. See the [validation guide](docs/validation.md) for the scope, limitations and commands to run the included tests.

## Code map

| Path | Purpose |
| --- | --- |
| [native.py](sts2gpu/native.py) | Construction, action masks, stepping, snapshots and restore |
| [native.cuh](sts2gpu/native.cuh) | CUDA campaign dispatch, observations and terminal handling |
| [route.cuh](sts2gpu/route.cuh) · [combat.cu](sts2gpu/combat.cu) | Campaign decisions and combat resolution |
| [tests/](tests/) | Interface checks, regression cases and an end-to-end winning replay |

## Acknowledgements

Thanks to iRyougi and the [sts2-sim contributors](https://github.com/iRyougi/sts2-sim). The upstream MIT notice is included in [LICENSE.sts2-sim](LICENSE.sts2-sim). This project is unaffiliated with and unendorsed by Mega Crit. It includes no game client, artwork or audio.
