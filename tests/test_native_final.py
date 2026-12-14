"""On-device assertions for forced plays, choice continuation, and card identity."""
import unittest
import torch

from sts2gpu.native import NativeRunEnv, native_card, RUN_CARDS
from sts2gpu.native_final import FINAL_CARDS


@unittest.skipUnless(torch.cuda.is_available(), "CUDA required")
class FinalCardTests(unittest.TestCase):
    def episode(self, *deck):
        return NativeRunEnv(1, character="Ironclad", encounter="CeremonialBeast",
                            deck=deck, autoreset=False)

    def act(self, env, action):
        self.assertTrue(int(env.legal[0]) & (1 << action), action)
        result = env.step(torch.tensor([action], device="cuda"))
        self.assertFalse(result.invalid.item())
        self.assertNotIn(result.outcome.item(), [2, 3])

    def play(self, env, name):
        count = int(env._battle[12, 0])
        hand = env._battle[42:42+count, 0].tolist()
        slot = [c & 2047 for c in hand].index(native_card(name))
        self.act(env, 1 + 2 * slot)

    def test_four_delayed_effects_in_one_turn(self):
        env=self.episode("TheBomb","TheBomb+","TheBomb","TheBomb+","DefendIronclad")
        env._battle[2].fill_(12)
        for name in ("TheBomb","TheBomb+","TheBomb","TheBomb+"):
            self.play(env,name)
        self.assertEqual(int(env._battle[1321,0]),4)
        self.assertEqual(int(env._battle[1456,0]),10)
        for _ in range(2):
            self.act(env,0)
            self.assertEqual(int(env._battle[1321,0]),4)
        self.act(env,0)
        self.assertEqual(int(env._battle[1321,0]),0)
        self.assertLessEqual(int(env._battle[20,0]),100)

    def test_registered(self):
        self.assertEqual(set(FINAL_CARDS) - set(RUN_CARDS), set())

    def test_hidden_gem_independent_replays(self):
        # Two identical physical copies must have independent replay counts,
        # and neither copy should inherit the Transfigure energy surcharge.
        env=self.episode("HiddenGem","HiddenGem+","BattleTrance","StrikeIronclad","StrikeIronclad")
        snap=env.snapshot()
        b=snap[2]
        b[2],b[12],b[13],b[340]=5,3,2,0
        for i,name in enumerate(("HiddenGem","HiddenGem+","BattleTrance")):
            b[42+i]=native_card(name)
        b[52:54]=native_card("StrikeIronclad")
        env.restore(snap)
        self.play(env,"HiddenGem")
        self.play(env,"HiddenGem+")
        self.play(env,"BattleTrance")
        hp=int(env._battle[20,0])
        energy=int(env._battle[2,0])
        self.play(env,"StrikeIronclad")
        first=hp-int(env._battle[20,0])
        self.assertIn(first,(18,24))
        self.play(env,"StrikeIronclad")
        self.assertEqual(hp-int(env._battle[20,0]),42)
        self.assertEqual(energy-int(env._battle[2,0]),2)

    def test_transfigure_long_chain(self):
        env=self.episode("StrikeIronclad","Transfigure+")
        for j in range(40):
            snap=env.snapshot()
            b=snap[2]
            if not j:b[42]=native_card("StrikeIronclad")
            b[2],b[12],b[43]=3,2,native_card("Transfigure+")
            env.restore(snap)
            self.act(env,3)
            self.assertEqual(int(env._battle[12,0]),1)
            self.assertAlmostEqual(float(env.features[0,65])*3,2+j,places=4)

    def test_rebound_returns_next_card(self):
        env = self.episode("Rebound+", "StrikeIronclad")
        self.play(env, "Rebound+")
        self.play(env, "StrikeIronclad")
        self.assertEqual(int(env._battle[20, 0]), 252-12-6)
        self.assertEqual(env._battle[12:16, 0].tolist(), [0, 1, 1, 0])
        self.assertEqual(int(env._battle[52+int(env._battle[340, 0]), 0]), native_card("StrikeIronclad"))

    def test_recall_from_discard(self):
        env = self.episode("StrikeIronclad", "DefendIronclad", "NeowsFury")
        self.play(env, "StrikeIronclad")
        self.play(env, "DefendIronclad")
        self.play(env, "NeowsFury")
        self.assertEqual(int(env.legal[0]), 7)
        self.act(env, 2)
        self.assertEqual(int(env.legal[0]), 3)
        self.act(env, 0)
        self.assertEqual(env._battle[12:16, 0].tolist(), [1, 0, 1, 1])
        self.assertEqual(int(env._battle[42, 0]), native_card("DefendIronclad"))

    def test_fool_auto_plays_the_selected_hand_cards(self):
        env = self.episode("TheFool+", "StrikeIronclad", "StrikeIronclad", "StrikeIronclad")
        self.play(env, "TheFool+")
        self.assertEqual(int(env._battle[20, 0]), 252-18)
        self.assertEqual(int(env._battle[2, 0]), 3)
        self.assertEqual(env._battle[12:16, 0].tolist(), [0, 0, 3, 1])

    def test_knifetrap_upgrades_shivs_in_exhaust(self):
        env = self.episode("KnifeTrap+", "Shiv", "Shiv")
        for name in ("Shiv", "Shiv", "KnifeTrap+"):
            self.play(env, name)
        self.assertEqual(int(env._battle[20, 0]), 252-8-12)
        self.assertEqual(env._battle[12:16, 0].tolist(), [0, 0, 1, 2])
        self.assertEqual(env._battle[244:246, 0].tolist(), [native_card("Shiv+")] * 2)

    def test_stun_and_delayed_block(self):
        env = self.episode("Whistle+")
        self.play(env, "Whistle+")
        self.assertEqual(int(env._battle[20, 0]), 252-44)
        self.act(env, 0)
        self.assertEqual(int(env._battle[0, 0]), 80)
        env = self.episode("ToricToughness+")
        self.play(env, "ToricToughness+")
        self.assertEqual(int(env._battle[1, 0]), 7)
        for expected in (7, 7, 0):
            self.act(env, 0)
            self.assertEqual(int(env._battle[1, 0]), expected)

    def test_stratagem_shuffled_draw_continuation(self):
        env = self.episode("Stratagem", "StrikeIronclad", "DefendIronclad")
        self.play(env, "Stratagem")
        self.act(env, 0)
        self.assertEqual(int(env.legal[0]), 6)
        self.act(env, 1)
        self.assertEqual(env._battle[12:16, 0].tolist(), [2, 0, 0, 0])
        self.assertEqual(int(env._battle[1281, 0]), 0)
