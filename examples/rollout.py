"""Sample legal actions and count outcomes without reading private state."""
import argparse

import torch

from sts2gpu import NativeRunEnv


@torch.no_grad()
def run(batch_size, steps, seed, ascension):
    env = NativeRunEnv(batch_size, character="all", ascension=ascension,
                       seed=seed, autoreset=True, strict=True)
    generator = torch.Generator(device=env.device).manual_seed(seed)
    counts = torch.zeros(4, dtype=torch.int64, device=env.device)
    for _ in range(steps):
        legal = env.action_mask()
        logits = torch.rand(legal.shape, generator=generator, device=env.device)
        actions = logits.masked_fill_(~legal, -1).argmax(dim=1)
        step = env.step(actions)
        counts += torch.stack([(step.outcome == 1).sum(), (step.outcome == -1).sum(),
                               step.truncated.sum(), step.invalid.sum()])
    wins, losses, truncations, invalid = counts.tolist()
    print(f"Transitions {batch_size * steps:,} | wins {wins} | losses {losses} | "
          f"truncations {truncations} | invalid {invalid}")
    if truncations:
        print("First truncation records", env.truncation_report()[:3])
    if invalid:
        raise RuntimeError("A sampled action was rejected")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--envs", type=int, default=256)
    parser.add_argument("--steps", type=int, default=512)
    parser.add_argument("--ascension", type=int, choices=range(11), default=0)
    parser.add_argument("--seed", type=int, default=1234)
    args = parser.parse_args()
    if args.steps < 1:
        parser.error("steps must be positive")
    run(args.envs, args.steps, args.seed, args.ascension)
