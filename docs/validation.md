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

参考为 [iRyougi/sts2-sim](https://github.com/iRyougi/sts2-sim/tree/b761177e0d8b78b850922df14f07a290c945295b) 的单人模拟器，提交 `b761177e0d8b78b850922df14f07a290c945295b`。默认规则使用 `sts2-sim-0.115.0.0`（标准单人 A0–A10）。以下是针对当前模拟规则源码的逐步一致性对照结果：

| Check suite | Recorded result |
| --- | --- |
| Adversarial combat cases | 512 combat edge-case scenarios × 128 seeds (65,536 battles), all matched C# step by step |
| Adversarial relic / deck / route cases | 51 scenarios × 128 seeds (6,528 checks), all matched C# step by step |
| Unit tests | 212 unit tests passed |
| Campaign parity matrix (27 cohorts) | 8,160 runs, 1.46M steps, 194M state checks total; all 13 live rerun and unseen blind cohorts matched 4,026 / 4,026 with zero state diffs or unmapped actions (including a 330-run unseen blind holdout) |
| Cross-character blind holdout | Separate 66-run cross-character blind check matched 66 / 66 step by step |
| Archived locked-action cohorts (14 cohorts) | Zero state errors or unmapped actions; only older recorded actions that became illegal after fixing rule bugs |
| Pre-release throughput run (Colab G4, RTX PRO 6000 Blackwell) | 786,432 A10 starts, 121,930,408 decisions in 25.288s (4.82M/s), 0 invalid actions, 0 structural errors, 13 timeouts at 4,096 steps |

The current update focuses on rule fixes and parity while further GPU throughput optimization is ongoing. The distributed translation unit omits separate training kernels and compiles offline with NVRTC for `compute_80` and `compute_120`. The local tests above exercise the release independently and do not reconstruct the entire reference comparison.

适用范围限定为已文档化牌堆与牌组上限内的标准单人 A0–A10 规则，不包含多人模式、模组或商业游戏客户端。部分内部测试工具未随公开包分发；验证结果不能用于推断策略胜率，也不能证明与商业游戏客户端完全一致。

## 报告差异 / Reporting a discrepancy

Please include the package version, PyTorch and CUDA versions, GPU, character, ascension, initial seed, batch size and row index. A minimal sequence of action IDs up to the first differing decision helps reproduce the issue. Include the observed and expected results and the reference revision. Avoid uploading credentials or private snapshots.
