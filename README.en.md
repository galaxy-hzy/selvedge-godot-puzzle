[中文](README.md) · **English**

# Selvedge · 织序

**One mechanical loom, twelve patterns.** Choose a pattern card for each pass of the shuttle to cross or flip coloured threads. In the final chapter, you also have to hit the required pins together on specific turns. Even a perfect final arrangement won’t count if you miss a pin.

![Eight moves into the final puzzle. The next pass must hit two pins at once.](evidence/frames/weave.png)

## Getting started

Open the [reference project](reference/project.godot) in Godot 4.7.2 Standard and press **F5**, or run `godot --path reference` from this directory. The game interface is in English. The control sheet and acceptance notes are in Chinese.

| Control | Action |
|---|---|
| **Enter** | Start |
| **I** | View the illustrated guide |
| Hover over a card | Preview the move |
| **1–5** or click a card | Play a card and send the shuttle across |
| **Z** / **R** | Undo / retry |
| **H** / **M** | Get a hint / open the level book |

For a quick tour, see the [title screen](evidence/frames/cover.png), [opening move preview](evidence/frames/preview.png) and [missed pin example](evidence/frames/miss.png). Replay any level as often as you like. Only your best star rating is saved.

## Using the project as a development task

| Purpose | Materials |
|---|---|
| Review the commission and set the task | [Requirements summary](docs/ORIGINAL.md), [development brief](docs/BRIEF.md), [standalone starter project](starter/project.godot), [environment](docs/ENVIRONMENT.md) |
| Conduct an independent playtest | [Controls, objectives and 100-point scoring rubric](docs/PLAYTEST.md) |
| Check the result | [Five criteria and evidence for R1–R9](docs/ACCEPTANCE.md), [reference solutions and shortest paths](docs/SOLUTIONS.md), [validation log](evidence/validation.log) |
| Review the delivery scope | [Design iterations and testing](docs/ITERATIONS.md), [sources and client licence](docs/RIGHTS.md), [file checksums](SHA256SUMS) |

The starter and reference projects run independently. Neither needs its sibling directories. The starter lets you browse all 46 cards across the 12 levels. Selecting a card only displays its original row number. Give participants the starter and the brief, keeping the finished game, test answers and evidence separate.

## Verification

```sh
python3 -B checks/verify.py --engine godot
python3 -B trace/trace.py
```

Local headless tests ran each main scene for 120 frames. The starter passed 76 assertions and the reference scene passed 366. The shortest solutions take 71 moves in total and earn all 36 stars. Two implementations cross-checked 50,592 layered states and 78,772 attempted transitions. Compare the [completed level book](evidence/frames/all_patterns.png) with the [thread order after each move](evidence/frames/turns.json).

The evidence includes 24 stills captured from the actual scenes before texture submission, plus viewport event replays. The log lists a known macOS sandbox certificate diagnostic separately. These tests did not cover desktop window behaviour, external hardware, human scoring or client acceptance. See [RIGHTS.md](docs/RIGHTS.md) for the scope of the client licence.

The [independent trace check](trace/README.md) recomputes all 71 moves against nine acceptance points and checks that four kinds of errors are rejected. The main manifest covers 60 files, with three additional entries in the trace appendix. This English README is supplementary.
