# sts2gpu

**用 PyTorch 在一张 NVIDIA GPU 上并行模拟多局《杀戮尖塔 2》。**

简体中文 · [English](README.en.md) · [接口说明](docs/api.md) · [验证范围](docs/validation.md) · [下载发行版](https://github.com/Tairitsu-Aya/sts2gpu/releases/latest)

`sts2gpu` 是面向策略研究的非官方单人模拟器。每局独立维护地图、牌组、敌人和随机流。一次 `env.step(actions)` 可以让一局打出卡牌，另一局选择路线，第三局领取奖励。规则在 CUDA 上推进，无需启动游戏客户端或运行 C# 进程。

- **整局模拟**　支持六个角色、三幕、进阶 0–10，涵盖战斗、先古之民、地图、事件、商店、休息、宝箱与奖励。
- **批量决策**　每局提供 96 维公开特征和 64 个动作槽。每一步都有当前合法动作掩码。
- **确定性回放**　用种子复现开局，用快照回到同一决策点，比较不同走法。

## 跑第一批对局

需要 Python 3.10+、NVIDIA GPU、兼容驱动和带 CUDA、NVRTC 的 PyTorch 2.2+。请先按 [PyTorch 安装指南](https://pytorch.org/get-started/locally/) 选择适合驱动的版本。已安装 CUDA 版 PyTorch 的环境可以直接执行以下命令。

```bash
git clone https://github.com/Tairitsu-Aya/sts2gpu.git
cd sts2gpu
python -m pip install -e .
python examples/rollout.py --envs 256 --steps 512 --ascension 10
```

[示例](examples/rollout.py)会从合法动作中随机采样，输出胜局、败局、截断和非法动作次数。首次运行需要即时编译 CUDA 内核，可能耗时数分钟。反复启动时，可以[开启编译缓存](docs/api.md#cache)。

## 接入自己的策略

下面的代码同时推进 256 局。接入模型时，把随机分数换成模型根据 `obs` 计算出的每局 64 个动作分数。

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

动作编号随当前界面变化。用 `mask` 屏蔽非法动作后再选择。默认启用自动重置，终局行返回刚结束一局的结果和下一局的初始观察。保存轨迹时请在下一步之前复制需要的张量。

想从同一局面尝试不同走法，可以运行 [examples/replay.py](examples/replay.py)。它保存一批开局，推进 32 步，恢复快照并重放同一组动作，最后逐字段检查结果。

## 验证范围

默认规则以 [iRyougi/sts2-sim v0.115.0.0](https://github.com/iRyougi/sts2-sim/tree/b761177e0d8b78b850922df14f07a290c945295b) 为参考。在此前的 Colab G4 对照中，4,092 局、836,356 步的已检查状态、随机流计数和终局相符。公开版沿用这套规则源码，已单独完成离线编译。上述对局数据来自发布前的验证构建。

测试没有穷举所有规则组合，也没有验证与游戏客户端完全一致。有关样本、已知限制和本地复验方法，请看[验证说明](docs/validation.md)。

## 项目入口

| 文件 | 内容 |
| --- | --- |
| [native.py](sts2gpu/native.py) | 环境构造、动作掩码、单步推进、快照和恢复 |
| [native.cuh](sts2gpu/native.cuh) | CUDA 整局调度、观察和终局处理 |
| [route.cuh](sts2gpu/route.cuh) · [combat.cu](sts2gpu/combat.cu) | 非战斗流程与战斗结算 |
| [tests/](tests/) | 可复跑的单元测试、边界案例和完整通关回放 |

## 致谢

感谢 iRyougi 和 [sts2-sim](https://github.com/iRyougi/sts2-sim) 的贡献者。上游 MIT 许可见 [LICENSE.sts2-sim](LICENSE.sts2-sim)。本项目与 Mega Crit 无隶属关系，未获官方认可，不包含游戏客户端、美术或音频。
