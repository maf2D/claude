---
name: implement
description: "[mine] Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

First, make sure you are on a branch for this work, created from `dev` (or the default branch if there is no `dev`).

Implement the work described by the user in the spec or tickets.

If the issue has a plan comment (`<!-- issue-plan -->`), follow it, and apply [clean-code](../clean-code/SKILL.md) plus the I and L steps of /solid; run /solid only for pieces the plan doesn't name.

Otherwise, use /solid when designing new modules, services or components.

Use /tdd where possible, at the seams the spec names; if it names none, /tdd confirms them with me.

Run typechecking regularly, and single test files regularly.

Done when every acceptance criterion in the spec has code and a passing test, and typecheck is green.

Then run /polish, passing it the spec or tickets you worked from. It runs the full test suite.

Leave the work uncommitted, and say so at the end.
