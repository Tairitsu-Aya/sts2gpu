"""Checks that also run on a CPU-only PyTorch installation."""
import json
from pathlib import Path
import unittest

import torch

from sts2gpu import NativeRunEnv, ROLES, REFERENCE_RULESET
from sts2gpu.native import FEATURES, native_card, native_source


class InterfaceTests(unittest.TestCase):
    def test_invalid_configuration_fails_before_device_setup(self):
        with self.assertRaises(ValueError):
            NativeRunEnv(0)
        with self.assertRaises(TypeError):
            NativeRunEnv(1, autoreset=1)
        for config in (dict(ascension=11), dict(max_steps=0), dict(ruleset="unknown")):
            with self.subTest(config=config), self.assertRaises(ValueError):
                NativeRunEnv(1, **config)

    def test_action_mask_includes_sign_bit(self):
        # Exercise the tensor-only decoding path without allocating a campaign.
        env = object.__new__(NativeRunEnv)
        env.device = torch.device("cpu")
        env.legal = torch.tensor([0, 1, -(1 << 63), -1], dtype=torch.int64)
        mask = env.action_mask()
        self.assertEqual(mask.shape, (4, 64))
        self.assertEqual(mask.dtype, torch.bool)
        self.assertEqual(mask.sum(1).tolist(), [0, 1, 1, 64])
        self.assertTrue(mask[1, 0] and mask[2, 63])

    def test_campaign_translation_unit(self):
        code = native_source(heroes=True, strict=True)
        for marker in ("#define NATIVE_STRICT 1", "void run_step(", "void run_observe("):
            self.assertIn(marker, code)
        self.assertEqual(FEATURES, 96)
        self.assertEqual(REFERENCE_RULESET, "sts2-sim-0.115.0.0")
        for role in ROLES:
            self.assertEqual(native_card("Strike"+role), native_card("StrikeIronclad"))

    def test_replay_fixture(self):
        file = Path(__file__).with_name("fixtures") / "campaign.json"
        replay = json.loads(file.read_bytes())
        self.assertIn(replay["role"], ROLES)
        self.assertEqual(len(replay["actions"]), 594)
        self.assertTrue(all(0 <= a < 64 for a in replay["actions"]))
        self.assertEqual(replay["outcome"], 1)
        self.assertGreater(replay["hp"], 0)


if __name__ == "__main__":
    unittest.main()
