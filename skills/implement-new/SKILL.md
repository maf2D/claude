---
name: implement-new
description: "[mine] Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

1. Make sure you are on a branch for this work, created from `dev` (or the default branch if there is no `dev`).
2. Read [solid](../solid/SKILL.md), and the repo standards and clean-code it points to.
3. Design: read the issue's body (`gh issue view <n>`), then its comments (`gh issue view <n> --comments`, which leaves out the body). If a comment holds a plan (`<!-- issue-plan -->`), follow it; do the solid pass for every piece the plan does not name.
4. Build test-first with /tdd at the seams in the plan's **Test at** list, else the ones the spec names. If neither names any, confirm them with me.

Done when every acceptance criterion in the spec has code and a passing test (or, where the repo standards say to check by hand, a manual check listed for me), the repo's check command (from the `Makefile` or `package.json`) is green, and every changed line follows the repo standards and clean-code.

Then call the Skill tool with "code-review-new". Give it the base branch and the spec (issue number or path).

After the review, fix missing requirements and broken repo standards, and run the check command again. List the other findings for me.
