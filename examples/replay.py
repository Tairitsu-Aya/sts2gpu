"""Restore a branch point and check that the same actions give the same results."""
import torch

from sts2gpu import NativeRunEnv


@torch.no_grad()
def main():
    env = NativeRunEnv(16, character="all", seed=42, ascension=10, autoreset=False)
    start = env.snapshot()
    actions = []
    for _ in range(32):
        mask = env.action_mask()
        action = mask.long().argmax(dim=1)
        actions.append(action)
        env.step(action)

    # The next call writes into the same result buffers, so copy them first.
    expected = [field.clone() for field in env.result]
    env.restore(start)
    for action in actions:
        env.step(action)

    for name, actual, saved in zip(env.result._fields, env.result, expected, strict=True):
        if not torch.equal(actual, saved):
            raise AssertionError(f"Replay diverged in {name}")
    print("Replay matched across all 16 runs.")


if __name__ == "__main__":
    main()
