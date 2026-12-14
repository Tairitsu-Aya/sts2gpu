"""GPU scheduler must not change lane identity, random draws or transitions."""
import unittest

import torch

from sts2gpu.native import NativeRunEnv


@unittest.skipUnless(torch.cuda.is_available(), "CUDA required")
class NativeDispatchTest(unittest.TestCase):
    @torch.no_grad()
    def test_exact_trace(self):
        n=4099
        cfg=dict(seed=926,character="all",strict=True,autoreset=True,ascension=10)
        ref=NativeRunEnv(n,**cfg)
        peers=[NativeRunEnv(n,**cfg,dispatch=mode,compact_reset=True) for mode in ("direct","hero","card")]
        peers.append(NativeRunEnv(n,**cfg,dispatch="local"))
        mismatch=torch.zeros((),dtype=torch.bool,device=ref.device)
        gen=torch.Generator(device=ref.device).manual_seed(271)
        for peer in peers:
            peer.restore(ref.snapshot())
        for step in range(176):
            legal=ref.action_mask()
            actions=torch.rand((n,64),device=ref.device,generator=gen).masked_fill_(~legal,-1).argmax(1)
            if step==3:
                actions[0]=-1
                actions[-1]=128
            ref.step(actions)
            for peer in peers:
                peer.step(actions)
                for actual,expected in zip(peer.result,ref.result):
                    mismatch.logical_or_((actual!=expected).any())
            if step%41==0:
                self.assertFalse(mismatch.item(),step)
                for peer in peers:
                    self.assertTrue(torch.equal(peer._route[:96],ref._route[:96]))
                    self.assertTrue(torch.equal(peer._rng,ref._rng))
        self.assertFalse(mismatch.item())
        self.assertFalse(ref.truncation_report())
        self.assertGreater((ref._rng[9]!=torch.arange(n,device=ref.device)+926).sum().item(),0)
