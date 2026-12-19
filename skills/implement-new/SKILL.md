---
name: implement-new
description: "[mine] Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

1. Make sure you are on a branch for this work, created from `dev` (or the default branch if there is no `dev`).
2. Read the rules. When two disagree, the higher one wins:
   1. The repo's coding standards: the file `CLAUDE.md` or `AGENTS.md` points to for writing code.
   2. [clean-code](../clean-code/SKILL.md)
   3. [solid](../solid/SKILL.md)
3. Design: if the issue has a plan comment (`<!-- issue-plan -->`), follow it; do the solid pass for every piece the plan does not name.
4. Build test-first with /tdd at the seams the spec names. If it names none, confirm them with me.
5. Run the repo's check command (from the `Makefile` or `package.json`) and single test files often.

Done when every acceptance criterion in the spec has code and a passing test, the check command is green, and every changed line follows the repo standards and clean-code.

Then call the Skill tool with "code-review" to review the work.

Leave the work uncommitted, and say so at the end.
