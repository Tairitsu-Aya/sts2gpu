# sts2gpu

**在一张 NVIDIA 显卡上并行跑《杀戮尖塔 2》整局，让 PyTorch 策略直接在 GPU 上读状态、选动作、推进游戏。**

简体中文 · [English](README.en.md) · [快速开始](#快速开始) · [接入策略](#接入-pytorch-策略) · [性能与验证](#性能与验证) · [API](docs/api.md) · [下载](https://github.com/Tairitsu-Aya/sts2gpu/releases/latest)

| 单卡模拟吞吐 | 逐步对照 | 整局覆盖 |
| :--- | :--- | :--- |
| **约 482 万次决策/秒** | **65,536 场对抗战斗 · 4,026 局实时整局** | **6 个角色 · 3 幕 · A0–A10** |
| 发布前 Colab G4 的 A10 压测 | 与固定版 sts2-sim 逐步核对，零状态偏差 | 从开局、选路和构筑到首领战 |

吞吐数据来自发布前的 Colab G4 基准测试，规则对照则基于当前模拟规则源码针对固定版 sts2-sim 完成。公开版可用下方的[测速代码](#性能与验证)在自己的显卡上测量。

## 为什么用 sts2gpu

假设你在测试一个选牌策略。你可以让 256 局同时运行，其中一些正在出牌，一些在商店，还有一些在选下一层的路线。模型一次输出整批动作分数，`env.step(actions)` 就能把各局推进到各自的下一个决策点。

| 你想做什么 | 模拟器如何支持 |
| --- | --- |
| 为强化学习采集轨迹 | 规则、随机流、观察和动作掩码都驻留在 GPU。每批只需一次策略前向和一次环境调用，内层循环无需逐局把状态拷回 CPU。 |
| 比较两种构筑或打法 | 在选牌、购物或战斗前保存快照，恢复后换一个动作，沿用相同的牌堆和随机状态，省去重跑前面几十层的时间。 |
| 评估完整策略 | 选路、事件、休息、药水与战斗共享同一局状态。默认自动重置已结束的行，其他局继续，无需等最长的一局结束。 |
| 复现异常 | 固定种子和动作序列即可回放。胜负、非法动作和截断分开记录，方便定位第一个异常决策。 |

## 快速开始

需要 **Python 3.10+、NVIDIA GPU 和带 CUDA、NVRTC 的 PyTorch 2.2+**。请先[安装匹配驱动的 PyTorch](https://pytorch.org/get-started/locally/)。无需游戏客户端、.NET 或单独安装 `nvcc`。首次启动会即时编译 CUDA 内核，可能需要几分钟，之后可[启用编译缓存](docs/api.md#cache)。

### 直接安装并跑 256 局 A10

```bash
python -m pip install https://github.com/Tairitsu-Aya/sts2gpu/releases/download/v0.1.1/sts2gpu-0.1.1-py3-none-any.whl
python -m sts2gpu.check_native --envs 256 --character all --ascension 10 --seed 42 --out runs/a10.json
```

内置策略会让这批对局分别运行到终局或步数上限。打开 `runs/a10.json`，查看 `by_role` 中各角色的胜局数和抵达第二、三幕的次数，查看 `fault_count` 确认有多少局被截断。`example` 保存一条可回放的动作序列。想单独测试静默猎手，把 `--character all` 改为 `--character Silent`。

### 从源码运行示例

```bash
git clone https://github.com/Tairitsu-Aya/sts2gpu.git
cd sts2gpu
python -m pip install -e .
python examples/rollout.py --envs 256 --steps 512 --ascension 10
python examples/replay.py
```

[rollout.py](examples/rollout.py) 每步随机选择合法动作，256 局并行推进 512 步，共尝试 **131,072 次决策**。[replay.py](examples/replay.py) 保存 16 局的快照并重放 32 步，逐字段检查恢复后的结果。

## 接入 PyTorch 策略

每行有 **96 维公开特征**和 **64 个动作槽**。动作编号随当前界面变化，选动作前用 `action_mask()` 屏蔽非法槽位。下面用一个未训练的线性层演示完整循环，替换 `policy` 即可接入自己的模型。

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

- **采集轨迹**　输出张量会复用。要保存动作前的观察，请在 `step()` 之前调用 `env.features.clone()` 或复制到预分配的缓冲区。
- **处理终局**　默认自动重置。终局行的 `step.outcome` 属于刚结束的一局，`step.features` 已经是下一局的初始观察。要冻结结果，请设置 `autoreset=False`。
- **保持吞吐**　示例把统计留在 GPU 上，循环结束才调用 `.tolist()`。在每一步都调用 `.item()`、`.cpu()` 或打印张量，会让 CPU 等待 GPU。

## 从同一局面试两种走法

下面从同一开局分别尝试前两个合法动作，查看剩余生命和后续可选动作。把 `snapshot()` 移到任意决策点，就能比较不同分支。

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

快照包含隐藏牌序与随机状态，适合搜索和调试。策略输入只使用公开特征和合法动作掩码。

## 性能与验证

在早先的 Colab G4 基准测试中，单张 **NVIDIA RTX PRO 6000 Blackwell Server Edition** 以严格模式运行 786,432 个 A10 开局，在 25.288 秒内完成 121,930,408 次决策，平均约 **482 万次/秒**。计时包含固定策略选招、规则推进和状态采集，排除初始化、首次编译和神经网络训练，该批次记录了 0 次非法动作、0 次结构错误和 13 次超时。本次更新以规则修复与一致性对齐为主，GPU 吞吐优化仍在持续推进中。

<details>
<summary><strong>在自己的 GPU 上测速</strong> · 复制运行，调整 batch 比较吞吐</summary>

下例用内置随机合法动作进行预热和计时。计时前后同步 CUDA，统计时剔除被拒绝的动作并单列截断次数。这里使用随机策略，与上面的固定策略压测负载不同。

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

规则对照以 [iRyougi/sts2-sim v0.115.0.0](https://github.com/iRyougi/sts2-sim/tree/b761177e0d8b78b850922df14f07a290c945295b)（标准单人 A0–A10）为参考，针对当前模拟规则验证了以下项目：

- **对抗与边界检查**：512 个战斗边界场景 × 128 个种子（共 65,536 场战斗）与 51 个遗物/牌组/路线场景 × 128 个种子（共 6,528 项检查）全部与 C# 逐步一致，212 项单元测试全部通过。
- **整局矩阵对照**：在覆盖 27 个批次的整局对照矩阵（8,160 局、146 万步、1.94 亿次状态核对）中，全部 13 个实时重跑与盲测批次达到 **4,026 / 4,026** 零状态偏差、零未映射动作（含 330 局未见盲测集，以及另行验证的 66 局跨角色盲测 **66 / 66** 一致）；其余 14 个早期锁定动作归档批次同样零状态偏差、零未映射动作，仅存在因规则漏洞修复后旧存档动作不再合法的记录。

上述测试限定在标准单人 A0–A10 及已文档化的牌堆与牌组上限内，不包含多人模式、模组或商业游戏客户端。公开发行的源码包省略了独立的训练内核，已针对 `compute_80` 与 `compute_120` 架构完成 NVRTC 离线编译验证。更多细节见[验证范围](docs/validation.md)。

想先验证一条完整通关路线，可在源码目录运行以下命令。测试在 CUDA Graph 中回放故障机器人的 594 步胜局，并核对最终楼层、生命值、幕数和胜负。

```bash
python -m unittest tests.test_campaign_native.NativeCampaign.test_native_win_inside_cuda_graph -v
```

## 项目入口

| 文件 | 内容 |
| --- | --- |
| [native.py](sts2gpu/native.py) | 环境构造、动作掩码、单步推进、快照和恢复 |
| [native.cuh](sts2gpu/native.cuh) | CUDA 整局调度、观察和终局处理 |
| [route.cuh](sts2gpu/route.cuh) · [combat.cu](sts2gpu/combat.cu) | 非战斗流程与战斗结算 |
| [tests/](tests/) | 可复跑的单元测试、边界案例和完整通关回放 |

## 致谢

感谢 iRyougi 和 [sts2-sim](https://github.com/iRyougi/sts2-sim) 的贡献者。上游 MIT 许可见 [LICENSE.sts2-sim](LICENSE.sts2-sim)。本项目与 Mega Crit 无隶属关系，未获官方认可，不包含游戏客户端、美术或音频。
