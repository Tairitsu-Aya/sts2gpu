"""Native orb queue tests. Run in the GPU integration job."""
import unittest

import torch

from sts2gpu.native import NativeRunEnv, RUN_CARDS, native_card
from sts2gpu.native_orbs import ORB_CARDS


KIND, VALUE, COUNT = 342+190, 342+200, 342+210


@unittest.skipUnless(torch.cuda.is_available(), "CUDA required")
class NativeOrbs(unittest.TestCase):
    def combat(self, card, relics=(), potions=(), enemy="LoneNibbit"):
        return NativeRunEnv(11, character="Defect", encounter=enemy, deck=[card]*8,
                            seed=54, relics=relics, potions=potions, autoreset=False)

    def act(self, env, action):
        self.assertTrue(env.action_mask()[:,action].all(), action)
        out = env.step(torch.full((env.n,),action,device=env.device,dtype=torch.int64))
        self.assertFalse(out.invalid.any())
        self.assertFalse(out.truncated.any())
        self.assertFalse(out.outcome.eq(3).any())
        return out

    def test_registered_cards_and_starter(self):
        self.assertTrue(set(ORB_CARDS) <= set(RUN_CARDS))
        env = self.combat("Dualcast", relics=None)
        self.assertTrue((env._battle[KIND] == 1).all())
        before = env._battle[20].clone()
        self.act(env, 1)
        self.assertTrue((env._battle[20] == before-16).all())
        self.assertTrue((env._battle[COUNT] == 0).all())

    def test_overflow_frost_focus_and_order(self):
        env = self.combat("Glacier", relics=["CrackedCore", "DataDisk"],
                          potions=["EnergyPotion"])
        self.act(env, 1)
        self.assertEqual(env._battle[KIND:KIND+3,0].tolist(), [1,2,2])
        before=env._battle[20].clone()
        self.act(env, 21)
        self.act(env, 1)
        self.assertTrue((env._battle[20] == before-9).all())
        self.assertEqual(env._battle[KIND:KIND+3,0].tolist(), [2,2,2])
        # Two six-block skills and a focused Frost evoke for six.
        self.assertTrue(env._battle[1].eq(18).all())
        self.act(env, 0)
        self.assertTrue(env._battle[0].eq(75).all())

    def test_dark_charge_and_multi_evoke(self):
        env = self.combat("Darkness+", potions=["FocusPotion"])
        self.act(env, 21)
        self.act(env, 1)
        self.assertTrue(env._battle[KIND].eq(3).all())
        self.assertTrue(env._battle[VALUE].eq(6+2*8).all())
        self.act(env, 0)
        self.assertTrue(env._battle[VALUE].eq(30).all())
        other = self.combat("MultiCast+", potions=["EssenceOfDarkness"])
        self.act(other, 21)
        self.assertTrue(other._battle[COUNT].eq(3).all())
        before = other._battle[20].clone()
        self.act(other, 1)
        self.assertTrue(other._battle[20].eq(before-24).all())
        self.assertTrue(other._battle[COUNT].eq(2).all())
        self.assertTrue(other._battle[2].eq(0).all())

    def test_plasma_is_not_modified_by_focus(self):
        env = self.combat("Fusion", relics=["GoldPlatedCables"], potions=["FocusPotion"])
        self.act(env, 21)
        self.act(env, 1)
        self.assertTrue(env._battle[KIND].eq(4).all())
        self.act(env, 0)
        self.assertTrue(env._battle[2].eq(5).all())

    def test_glass_hits_each_enemy_and_decays(self):
        env = self.combat("Glasswork", enemy="Nibbits")
        self.act(env,1)
        before = env._battle[[20,31]].clone()
        self.act(env,0)
        self.assertTrue((env._battle[[20,31]] == before-4).all())
        self.assertTrue(env._battle[VALUE].eq(3).all())

    def test_power_and_potion_replays(self):
        env = self.combat("Storm", relics=["CrackedCore"])
        self.act(env, 1)
        self.assertTrue(env._battle[COUNT].eq(1).all())
        self.act(env, 1)
        self.assertTrue(env._battle[COUNT].eq(2).all())
        replay = self.combat("Zap", potions=["Duplicator"])
        self.act(replay, 21)
        self.act(replay, 1)
        self.assertTrue(replay._battle[COUNT].eq(2).all())
        self.assertTrue(replay._battle[2].eq(2).all())
        self.assertTrue(replay._battle[14].eq(1).all())

    def play_named(self, env, name):
        hand = env._battle[42:52].T
        slots = torch.arange(10,device=env.device)
        choices = ((hand & 65535) == native_card(name)) & (slots < env._battle[12,:,None])
        choices &= env.action_mask()[:,1:21:2]
        self.assertTrue(choices.any(1).all(),name)
        result = env.step(2*choices.int().argmax(1)+1)
        self.assertFalse(result.invalid.any())
        self.assertTrue(result.outcome.eq(0).all())

    def test_generated_status_hooks_and_rocket_cost(self):
        deck=["Smokestack","TrashToTreasure","FightThrough","RocketPunch","Zap"]
        env=NativeRunEnv(5,character="Defect",encounter="LoneNibbit",deck=deck,relics=[],autoreset=False)
        before=env._battle[20].clone()
        for card in deck[:3]:
            self.play_named(env,card)
        self.assertTrue(env._battle[COUNT].eq(2).all())
        self.assertTrue((before-env._battle[20]).eq(10).all())
        self.assertTrue(env._battle[2].eq(0).all())
        self.play_named(env,"RocketPunch")
        self.assertTrue(env._battle[2].eq(0).all())

    def test_hologram_selection_and_scavenge(self):
        env=NativeRunEnv(5,character="Defect",encounter="LoneNibbit",relics=[],
                         deck=["Zap+","DefendDefect","Hologram+","Scavenge","ColdSnap"],
                         autoreset=False)
        self.play_named(env,"Zap+")
        self.play_named(env,"DefendDefect")
        self.play_named(env,"Hologram+")
        self.assertEqual(env.legal.tolist(), [6]*env.n)
        self.act(env,1)
        self.assertTrue(env._battle[44].eq(native_card("Zap+")).all())
        self.play_named(env,"Scavenge")
        self.act(env,1)
        self.assertTrue(env._battle[15].eq(1).all())
        self.act(env,0)
        self.assertTrue(env._battle[2].eq(5).all())

    def test_recursive_autoplay_consumes_no_additional_energy(self):
        env=self.combat("Uproar",enemy="CeremonialBeast")
        before=env._battle[20].clone()
        self.act(env,1)
        # There are exactly three more attacks in Draw. Each queues its
        # successor before going to discard, so none can be selected twice.
        self.assertTrue((before-env._battle[20]).eq(48).all())
        self.assertTrue(env._battle[14].eq(4).all())
        self.assertTrue(env._battle[2].eq(1).all())

    def test_echo_duplicator_and_permanent_growth(self):
        env = self.combat("GeneticAlgorithm",potions=["Duplicator"])
        self.act(env,21)
        self.act(env,1)
        self.assertTrue(env._battle[1].eq(5).all())
        self.assertTrue(env._battle[15].eq(1).all())
        self.assertTrue(((env._route[32:40]>>16).sum(0)==6).all())
