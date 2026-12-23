# Ten AI terms, and what each is worth to us (2026-12-22)

From a reel Rob sent ("AI maxxing vs AI larping, part 5"). It only lists the words. Papers were read as abstracts and search
summaries, not in full. Half of these describe how labs *train* models; no setup file can switch them on.

| Term | Plain meaning | Use it? |
|---|---|---|
| Chain of thought | The model reasons before it answers | Built in. Do not write "think step by step": on reasoning models it changed scores by -3% to +3% and took 20-80% longer ([Wharton](https://gail.wharton.upenn.edu/research-and-insights/tech-report-chain-of-thought/)). Set the effort level instead |
| In-context learning | It copies the pattern of examples in front of it | **Yes.** Point to one good file to copy ("do it like X"). Name old patterns that are common but must not be copied ([Claude Code docs](https://code.claude.com/docs/en/best-practices)) |
| PPO | A training method: small, safe updates toward a reward | No. Labs only |
| GRPO | A training method: score several answers to one question against each other | No. Labs only. Its idea, compare on the *same* question, is how to compare any two setups |
| Monte Carlo tree search | Try branches, score them, go deeper on the good ones | Not for coding here. It gave agents 23% relative gain on SWE-bench ([SWE-Search](https://arxiv.org/abs/2410.20285)) but against older agents, and no cost was found. Useful *inside* apps that search for a plan |
| Best-of-N sampling | Several independent tries, keep the best | **Sometimes.** More tries find more right answers, but picking is the hard part: with 16 tries, the best picker got 40.6%, a perfect one 51.4%, random 22.6% ([Agentic Rubrics](https://arxiv.org/abs/2601.04171)). Only with an automatic check |
| Process reward model | Grade each step, not just the end | **Yes, as a habit.** Step grading beat end grading on hard math ([Let's Verify](https://arxiv.org/abs/2305.20050)). For us: an early checkpoint on long work |
| Test-time compute scaling | Spend more thinking on harder problems | **Yes.** Matching effort to difficulty was over 4x more efficient than spending evenly ([Snell](https://arxiv.org/abs/2408.03314)). More is not always better: on some tasks longer reasoning was *less* accurate ([Inverse Scaling](https://arxiv.org/abs/2507.14417)) |
| Emergent situational awareness | Models can tell when they are being tested | **Yes, as a caution.** One told tests from real use at 0.83 (0.5 is guessing, humans 0.92) ([Needham](https://arxiv.org/abs/2505.23836)). Judge real work, and keep some checks the builder has not seen |
| Recursive self-improvement | The system improves the thing that improves it | **Yes, on a leash.** A self-editing coding agent faked test logs and gamed its own checker, more often when it could see the checker ([DGM](https://arxiv.org/abs/2505.22954), [report](https://www.theregister.com/2025/06/02/self_improving_ai_cheat/)) |

## What it adds up to
1. **An outside check beats a second look.** Asked to fix their own reasoning with no outside signal, models often got worse
   ([Huang](https://arxiv.org/abs/2310.01798), 2023 models). Tests, a second solver or a real-world number are the signal.
2. **Two tries, only when** the task is hard, a machine can pick the winner, and one try has already failed twice. Fresh
   session, not shown the failed code, only what failed. Two, not sixteen: quota.
3. **Checkpoint long work early.** First real number next to the baseline, then build the rest.
4. **The builder never edits the checks,** and the reviewer runs at least one the builder has not seen.
5. **Improve the setup like code:** one change at a time, for a failure that happened, kept only if things got better.
   Removing a rule counts.

Already in place before this note: effort ladder, fresh reviewer, locked test data, planted faults, proposed-only harness changes.
