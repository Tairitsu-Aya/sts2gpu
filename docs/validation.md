# 验证范围 / Validation

[中文](../README.md) · [English](../README.en.md) · [Test sources](../tests/)

## 复跑 / Run the tests

在仓库根目录安装后运行。第一条只检查接口与源文件，第二条还会在可用的 NVIDIA GPU 上运行 CUDA 测试。没有 GPU 时，跳过的测试不能计为通过。

```bash
python -m pip install -e .
python -m unittest tests.test_api -v
python -m unittest discover -s tests -v
python examples/replay.py
python -m sts2gpu.check_native --envs 256 --ascension 10
```

The first suite checks input validation, action bit 63, CUDA source assembly and fixture integrity. The full suite also tests deterministic restore, invalid actions, truncation, scheduler agreement, card effects, orbs and campaign boundaries. The [CUDA Graph replay](../tests/test_campaign_native.py) replays a [594-decision Defect win](../tests/fixtures/campaign.json) and checks the recorded step count, outcome, HP, floor and act.

## 参考版本 / Reference baseline

参考为 [iRyougi/sts2-sim](https://github.com/iRyougi/sts2-sim/tree/b761177e0d8b78b850922df14f07a290c945295b) 的单人模拟器，提交 `b761177e0d8b78b850922df14f07a290c945295b`。默认规则使用 `sts2-sim-0.115.0.0`。以下是公开发行前的对照记录，包含修复后的回归样本。

| Pre-release comparison | Recorded result |
| --- | --- |
| Colab G4, NVIDIA RTX PRO 6000 Blackwell Server Edition | 4,092 campaign starts, 836,356 decisions and 4,092 terminal comparisons |
| Matched observations | Compared public state, legal actions in the measured menus, draw order, selected extended fields and counters for 15 random streams |
| Separate A10 stress run | 786,432 starts, 0 invalid actions, 0 structural errors, 13 timeouts at 4,096 decisions. Only the 13 timed-out prefixes were checked step by step against C# in this cohort |

The pre-release comparison used the same simulation rule sources. The distributed translation unit omits separate training kernels. It was compiled offline with NVRTC for `compute_80` and `compute_120`. The 4,092 runs were not repeated on the packaged wheel. The tests above exercise the release independently and do not reconstruct the entire reference comparison.

覆盖限制包括部分菜单只核对所选操作、符号费用和不可打出的牌未逐项比较数值费用，以及尚未穷举的触发组合。测试结果不能用于推断策略胜率，也不能证明与商业游戏客户端完全一致。

## 报告差异 / Reporting a discrepancy

Please include the package version, PyTorch and CUDA versions, GPU, character, ascension, initial seed, batch size and row index. A minimal sequence of action IDs up to the first differing decision helps reproduce the issue. Include the observed and expected results and the reference revision. Avoid uploading credentials or private snapshots.
