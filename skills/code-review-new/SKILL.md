---
name: code-review-new
description: "[mine] Two-axis review (Standards and Spec) of a branch, commit, PR or uncommitted work, in line with the solid, clean-code and polish skills. Use when the user or another skill names code-review-new."
---

Two-axis review (**Standards** and **Spec**) of the changes the user names.

## Process

### 1. Pin the changes

Pick the diff command by what the user asked for:

- **Since a point** ("since X", or a base branch given by the caller): `git diff $(git merge-base <fixed-point> HEAD)`. It includes uncommitted work. Also read the new files from `git -C "$(git rev-parse --show-toplevel)" ls-files --others --exclude-standard`. Commits: `git log <fixed-point>..HEAD --oneline`.
- **Work in progress**: the same, with `HEAD` as the fixed point.
- **A branch** ("review branch X", "review my branch"): X is the end point; its base is `dev`, or the default branch if there is no `dev`. X is checked out → the same as "since" that base. Else `git diff <base>...X`. Commits: `git log <base>..X --oneline`.
- **One commit** ("review commit X"): `git show <sha>`.
- **A PR**: `gh pr diff <n>`. Commits: `gh pr view <n> --json commits`. Get its files with `git fetch origin pull/<n>/head`; its sha is `gh pr view <n> --json headRefOid`.

For a commit, a PR or a branch that is not checked out, the **review version** is that sha or branch: read files with `git show <review version>:<path>`. Else it is the working tree.

If none fits, ask what to review.

Before going further, confirm the commit, ref or PR exists and there is something to review: a non-empty diff or new files.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. The spec the user or the calling skill named: a path or an issue number.
2. Issue references (`#123`, `Closes #45`, GitLab `!67`, etc.) in the commit messages and, for a PR, its description (`gh pr view <n> --json body`).
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
4. If nothing is found, ask the user where the spec is.

Fetch an issue's body and its comments, with the workflow in `docs/agents/issue-tracker.md` if it exists. On GitHub that takes two commands: `gh issue view <n>` for the body, then `gh issue view <n> --comments`, which leaves out the body.

### 3. Identify the standards sources

The coding standards that `CLAUDE.md` or `AGENTS.md` points to, and anything else in the repo that documents how code should be written, such as `CODING_STANDARDS.md` or `CONTRIBUTING.md`.

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below: a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Four rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Like any standard here, skip anything tooling already enforces.
- **The user's design rules override too.** Read `~/.claude/skills/solid/SKILL.md` and `~/.claude/skills/clean-code/SKILL.md`. Suppress a smell they allow, such as two copies for two actors, or chained plain data.
- **Settled stays settled.** Read `~/.local/state/claude-polish/<slug>.md` if it exists; the slug is `dirname "$(git rev-parse --path-format=absolute --git-common-dir)" | tr / -`. An entry is live while its `code` lines are still in the file. Drop a smell that repeats a live `rejected`, `tie` or `dropped` entry, or would undo a live `fixed` one.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### 4. Spawn both sub-agents in parallel

**Standards sub-agent prompt** should include:

- The full diff command, the commit list, and the paths of new untracked files, to read whole.
- The review version, and how to read files at it.
- The list of standards-source files you found in step 3, **plus the smell baseline and its four rules from step 3** pasted in full (the sub-agent has no other access to them).
- The path or contents of the spec, used only to judge Speculative Generality. No spec: report that smell only when nothing uses the abstraction.
- The brief: "Report, per file/hunk where relevant, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Under 400 words."

**Spec sub-agent prompt** should include:

- The full diff command, the commit list, and the paths of new untracked files, to read whole.
- The review version, and how to read files at it.
- The path or fetched contents of the spec.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words."

If the spec is missing, skip the Spec sub-agent and note this in the final report.

### 5. Aggregate

Present the two reports under `## Standards` and `## Spec` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings.

End with a one-line summary: total findings per axis, and the worst issue _within each axis_ (if any).
