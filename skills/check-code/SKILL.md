---
name: check-code
description: Check changes, a commit, files, a folder or some logic against the solid and clean-code rules. Reports first, fixes only what you pick.
disable-model-invocation: true
argument-hint: "[path | commit | a..b | words like \"the login logic\"]"
---

Check code against **all** the rules at once and return one list of real problems, or say the code is OK. Both answers are equally good results.

You are the **coordinator**: sub-agents read the code and judge it; you pass their text along. The code stays untouched until the user picks what to fix, and every change stays uncommitted.

`<skill>` below is this skill's folder. Every agent is a fresh `general-purpose` agent. Give it full paths, since it sees only its prompt.

## 1. List the files

Run `<skill>/scripts/list-files.sh` with the user's argument, from the repo being checked:

- nothing → no argument: uncommitted changes, else the branch's own commits;
- a path, commit or range → pass it as it is;
- words ("the login logic") → find the files that hold that logic, from its entry point down to its last call, then pass their paths.

`FILES: 0` → say there is no code to check, and stop. More than 40 files → tell the user the `FILES` and `AGENTS` numbers and wait for a yes.

Find the repo's coding standards: the file `CLAUDE.md` or `AGENTS.md` points to for writing code, else none.

Done when you hold the script's output and the standards path (or "none").

## 2. Check

Start all checkers in one message. Each prompt says: read `<skill>/CHECKER.md` and follow it; then the script's `ROOT`, `SCOPE`, `DIFF` and `UNTRACKED` lines, the standards path, its **job** and its files.

| Files | Checkers |
| --- | --- |
| 1-5 | one `opus`, job `files and logic`, all files |
| 6 or more | per group: two `sonnet`, job `files`, that group's files, the second told to read them in reverse order. Plus one `opus`, job `logic`, all files |

Done when every checker has reported. A checker that failed is started once more; if it fails again, its files are **unchecked** and the final report names them.

## 3. Judge

Start one `opus` agent. Its prompt says: read `<skill>/JUDGE.md` and follow it; then the same script lines, the standards path, and every finding word for word. No findings at all → skip the judge.

## 4. Report

Nothing kept → `Code is OK, nothing to fix.` plus the number of files checked, and stop.

Otherwise one numbered list, worst first, in plain English. Each item:

- the problem in one line, with `file:line` for each place;
- what will go wrong if it stays;
- the fix, as short before and after code.

Unchecked files get one line. Then ask which numbers to fix, and wait.

## 5. Fix what the user picked

1. Run `<skill>/../polish/scripts/savepoint.sh save` and keep the id as **before**.
2. Start one `opus` agent with all picked items, the standards path and the paths of `solid/SKILL.md` and `clean-code/SKILL.md`. It applies all of them together, keeps behaviour the same, changes only what the items need, runs the repo's typecheck and the tests for the touched files, and reports the results.
3. Run the save command again: **after**. Start one `opus` agent to read `git diff <before> <after>` and answer two questions: did behaviour change, and does any changed line break a rule in `CHECKER.md`'s rule files? Its scope is that diff only.
4. A yes → one more fixer for exactly that, then run the tests again. Still wrong → tell the user instead of trying again.

Finish with what changed, the test result, and that it is uncommitted.

## Items the user rejects

When the user rejects an item, offer to write its reason as a one-line *why* comment at that place. Checkers respect such comments, so the next run leaves it alone.
