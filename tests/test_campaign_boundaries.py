"""Strict A10 prefixes where a fresh FullSim comparison exposed a difference."""
import unittest
import torch

from sts2gpu.native import NativeRunEnv, native_card

PREFIXES = {
    1: ("Necrobinder", 72057594055562315, (
        0,1,21,1,23,11,7,2,2,3,0,9,1,1,4,0,10,3,3,1,0,9,1,4,0,5,0,0,
        0,1,1,0,1,2,2,1,13,3,3,7,3,1,0,7,7,3,7,0,7,5,1,1,5,1,4,3,
        0,2,1,12,1,1,0,7,7,3,3,0,5,5,5,0,1,5,5,1,1,0,5,5,1,5,1,1,
        3,0,1,9,11,0,1,1,15,1,21,23,1,25,7,1,1,5,0,1,3,3,3,0,2,1,1,0,
        7,5,1,3,6,0,0,0,1,17,3,21,3,5,1,0,3,1,1,3,5,1,0,9,1,1,3,0,
        3,7,1,5,1,0,1,5,1,1,3,0,3,1,1,7,5,1,0,1,5,3,0,7,1,1,1,1,
        0,9,3,3,0,5,1,3,3,0,9,3,3,1,1,0,9,7,1,1,1,0,5,3,5,3,0,9,
        3,1,0,1,1,3,3,5,0,3,1,1,1,0,1,3,6,2,2,1,21,1,1,3,1,0,3,1,
        3,3,3,0,5,1,9,0,1,5,5,1,0,1,4,
    )),
    2: ("Ironclad", 72057594039474948, (
        0,1,1,3,5,0,2,5,0,4,2,0,32,3,33,0,30,1,3,5,0,21,1,1,5,7,0,9,
        1,1,0,1,5,1,0,1,1,1,0,1,1,12,1,7,1,0,1,1,1,0,5,7,0,3,3,1,
        0,9,3,1,3,6,0,1,13,0,3,1,0,1,3,5,0,21,3,7,1,0,9,3,0,3,1,6,
        0,1,1,0,0,0,1,0,1,13,0,1,5,3,0,3,5,0,7,7,0,3,7,1,0,1,6,30,
        0,8,4,0,3,34,1,0,30,41,1,0,40,42,5,0,53,53,0,54,1,2,5,0,0,1,2,0,
        0,3,3,3,1,0,5,0,3,5,0,5,5,4,0,3,3,4,0,8,33,1,0,34,7,30,0,5,
        34,30,0,34,1,5,0,0,3,7,7,1,5,0,5,7,9,3,0,9,7,11,5,5,0,13,1,3,
        5,1,21,5,3,7,0,1,3,1,7,0,7,1,3,0,3,7,0,5,1,3,0,
    )),
    6: ("Defect", 72057594039588698, (
        1,1,1,7,1,1,0,3,1,3,0,9,7,1,
    )),
    9: ("Necrobinder", 72057594039255958, (
        1,0,3,7,5,0,7,3,3,0,3,3,1,0,9,7,1,3,6,0,21,1,1,1,3,3,0,4,
        8,31,0,1,30,30,0,1,2,1,6,0,2,6,1,6,0,0,1,2,1,3,1,0,0,7,7,3,
        0,7,3,3,0,1,1,5,0,0,1,5,3,5,0,7,3,3,0,7,7,3,0,7,5,7,0,5,
        9,3,0,1,1,3,6,1,1,12,0,1,0,1,1,1,13,1,21,1,1,1,7,5,0,9,1,1,
        3,0,1,8,4,0,12,5,8,0,
    )),
    13: ("Silent", 72057594039728221, (
        1,0,1,5,7,0,1,1,5,0,1,3,3,1,0,5,1,1,3,0,3,1,5,0,0,1,2,0,
        5,2,4,12,1,0,1,0,2,0,3,0,3,9,9,3,0,9,1,0,3,3,1,5,5,0,5,1,
        1,1,0,4,1,16,3,1,4,0,4,1,10,3,11,9,9,3,2,0,3,1,1,3,0,1,9,9,
        5,5,0,10,4,0,10,31,31,1,0,
    )),
    15: ("Defect", 72057594039475994, (
        0,0,9,5,5,0,3,1,1,0,3,5,1,3,4,0,7,1,3,0,5,5,5,0,21,3,5,1,
        1,5,3,1,0,4,0,0,1,9,0,0,1,1,10,0,1,12,0,1,0,7,3,1,3,1,0,3,
        9,1,1,0,9,1,1,0,3,3,3,1,1,0,5,5,5,0,3,1,5,1,0,3,5,1,1,1,
        0,1,2,3,6,0,0,0,5,1,3,1,0,21,1,3,1,7,0,7,5,5,3,0,3,7,1,0,
        3,1,2,3,4,0,1,5,1,0,3,3,7,7,1,1,0,3,1,1,5,1,1,1,5,3,0,5,
        1,3,5,3,0,7,21,3,6,0,3,7,2,0,6,1,5,2,0,3,7,5,1,3,3,0,5,2,
        2,0,9,5,2,1,0,5,1,4,4,0,3,5,1,0,1,7,33,1,0,3,31,32,30,0,9,30,
        32,31,0,34,1,30,30,0,33,1,34,0,32,32,1,0,0,1,5,1,1,0,3,7,5,0,8,1,
        1,31,1,0,3,5,30,1,3,6,0,0,
    )),
}


@unittest.skipUnless(torch.cuda.is_available(),"CUDA required")
class CampaignBoundaryTests(unittest.TestCase):
    def prefix(self,key):
        role,seed,actions=PREFIXES[key]
        env=NativeRunEnv(1,character=role,seed=seed,ascension=10,strict=True,autoreset=False)
        invalid=torch.zeros(1,dtype=torch.bool,device=env.device)
        for a in torch.tensor(actions,device=env.device,dtype=torch.long)[:,None].unbind():
            step=env.step(a)
            invalid.logical_or_(step.invalid|step.truncated|step.terminated)
        self.assertFalse(invalid.any(),(key,env.truncation_report()))
        return env

    def test_returning_stolen_card_is_a_required_choice(self):
        env=self.prefix(1)
        self.assertEqual(int(env._route[901,0])&2047,native_card("RightHandHand"))
        self.assertFalse(int(env.legal[0])&1)
        self.assertTrue(int(env.legal[0])&(1<<13))

    def test_escape_omits_gold_draw_without_shifting_the_other_offers(self):
        env=self.prefix(2)
        self.assertEqual(int(env._route[28,0]),0)
        self.assertEqual(int(env._route[30,0]),3)
        self.assertEqual(env._route[64:67,0].tolist(),
                         [native_card(name) for name in ("Cinder","Taunt","Vicious")])

    def test_modded_cost_increases_on_replay(self):
        env=self.prefix(6)
        self.assertEqual(int(env._battle[43,0])&2047,native_card("Modded"))
        self.assertEqual(int(env._battle[2,0]),0)
        self.assertFalse(env.action_mask()[0,3])

    def test_poison_summons_wait_for_the_next_enemy_side(self):
        env=self.prefix(13)
        self.assertEqual(int(env._battle[0,0]),57)
        self.assertEqual([int(env._battle[k,0]) for k in (31,438,449,460)],[7,9,22,21])

    def test_wongo_bargain_pulls_happy_flower_from_the_front(self):
        env=self.prefix(15)
        self.assertEqual(int(env._route[2,0]),146)
        self.assertTrue(int(env._route[320,0]) & (1 << (36-32)))

    def test_doomed_slime_skips_intent_roll_after_its_last_attack(self):
        env=self.prefix(9)
        self.assertEqual(int(env._battle[3,0]),5)
        self.assertEqual(int(env._battle[0,0]),52)
        self.assertEqual(int(env._battle[31,0]),4)
