---
name: implement-stepwise
description: "[mine] Implement like /implement, but stop at a checkpoint after each logical part so I can read the code."
disable-model-invocation: true
---

Follow [implement](../implement/SKILL.md) in full, with **checkpoints** added to its steps 3 and 4. I read the code as you write it, so each checkpoint is a wanted stop.

A **checkpoint** means: end your turn and wait for my reply. Before you end it, write:

- what this part does, in one line;
- the files and functions to read, in reading order;
- the check command result;
- the next part, in one line.

On my reply, apply any corrections to the part just built first, then start the next part.

Where the checkpoints go:

1. **Plan checkpoint**, after the Design step and before any code: list the parts in build order. One part is one acceptance criterion from the spec, built as one or more tdd slices. Split a criterion that needs more than about 150 changed lines into smaller parts; put shared groundwork (types, wiring) in the part that first needs it.
2. **Part checkpoint**, after each part: its tests are green and the check command has run.

The last part checkpoint comes before the code-review call. Start the review only after my reply to it.
