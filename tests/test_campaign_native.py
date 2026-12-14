"""End-to-end run tests. No dotnet, external assets or process bridge."""
import json
from pathlib import Path
import unittest
from unittest.mock import patch

import torch
from sts2gpu import NativeRunEnv


@unittest.skipUnless(torch.cuda.is_available(), "CUDA required")
class NativeCampaign(unittest.TestCase):
    def test_native_win_inside_cuda_graph(self):
        # Record a complete public-policy standard-start GPU trajectory on one
        # CUDA stream. On replay, no Python, C# or host callback can make moves.
        path = Path(__file__).with_name("fixtures") / "campaign.json"
        trace = json.loads(path.read_bytes())
        self.assertEqual(trace["outcome"],1)
        stream = torch.cuda.Stream()
        with torch.cuda.stream(stream):
            env = NativeRunEnv(1, seed=trace["seed"], character=trace["role"], autoreset=False,strict=True)
            actions = torch.tensor(trace["actions"],device="cuda",dtype=torch.long).view(-1,1)
            env.step(actions[0])
            env.reset()
            bad = torch.zeros_like(env.legal)
            graph = torch.cuda.CUDAGraph()
            with patch("subprocess.Popen", side_effect=AssertionError("CPU engine used")):
                with torch.cuda.graph(graph, stream=stream):
                    env.reset()
                    bad.zero_()
                    for action in actions.unbind():
                        row = env.step(action)
                        bad.add_(row.invalid)
                for _ in range(2):
                    graph.replay()
                    self.assertEqual(int(bad.item()),0)
                    self.assertEqual(row.steps.item(),len(actions))
                    self.assertEqual((row.outcome.item(),row.hp.item(),row.floor.item(),row.act.item()),
                                     (1,trace["hp"],trace["floor"],3))
                    self.assertFalse(env.legal.any())

    def test_seed_replay_and_private_state(self):
        env = NativeRunEnv(131,seed=251,character="all")
        for _ in range(15):
            env.random_step()
        snap = env.snapshot()
        obs,mask = env.features.clone(),env.legal.clone()
        altered = list(snap)
        altered[4] = altered[4].clone()
        altered[4][1:9].bitwise_not_()
        env.restore(altered)
        self.assertTrue(torch.equal(env.features,obs))
        self.assertTrue(torch.equal(env.legal,mask))
        env.restore(snap)
        for _ in range(128):
            env.random_step()
        expected = [t.clone() for t in env.result]
        env.restore(snap)
        for _ in range(128):
            env.random_step()
        self.assertTrue(all(torch.equal(a,b) for a,b in zip(expected,env.result)))

    def test_illegal_and_time_limit(self):
        env = NativeRunEnv(3, max_steps=1, seed=0,character="all")
        before = env.features.clone()
        row = env.step(torch.tensor([-1,63,2**40],device="cuda"))
        self.assertTrue(row.invalid.all() and (row.steps==0).all())
        self.assertTrue(torch.equal(before,row.features))
        row = env.random_step()
        self.assertTrue(row.truncated.all() and not row.terminated.any())
        self.assertEqual([r["reason"] for r in env.truncation_report()],[1,1,1])
        next_obs = env.features.clone()
        env.reset(3)
        self.assertTrue(torch.equal(env.features,next_obs))
        self.assertEqual(env.truncation_report(),[])
        with self.assertRaises(ValueError):
            NativeRunEnv(1,encounter="Unregistered")
        with self.assertRaises(ValueError):
            NativeRunEnv(1,deck=["NotACard"])
