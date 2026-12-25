---
name: polish
description: "[mine] Check the design of uncommitted changes, a file, a folder or a commit against SOLID, clean code and common sense. Reports first, fixes only what you pick."
disable-model-invocation: true
argument-hint: "[file | folder | commit | range]"
---

Judge whether the code's design is **OK**. "OK" is a full, successful result: most good code gets it.

You are the **coordinator**. Reviewers find, one judge decides, you talk to the user and apply the fixes they pick. The user is not a native English speaker: plain words, short sentences.

## Terms

- **Target**: the code under check. A **diff target** (uncommitted changes, commit, range) is judged on what the change added or made worse. A **whole target** (file, folder) is judged on everything in it.
- **Part**: 1–3 closely related files, such as a module, its test and its nearest helper. A file over ~400 lines is a part alone.
- **Finding**: a possible problem from a reviewer. **Item**: a finding the judge kept; only items reach the user.
- **Decisions file**: what the user and the judge settled in earlier runs of this repo. Path: `~/.local/state/claude-polish/<slug>.md`, where the slug is `dirname "$(git rev-parse --path-format=absolute --git-common-dir)" | tr / -`.
- **Gate**: typecheck plus the tests for the touched files, with the commands the repo documents.
- **Save point**: a snapshot of the working tree. `scripts/savepoint.sh save` (in this skill's folder) prints an id; `scripts/savepoint.sh restore <id>` puts the tree back.

## 1. Pin the target

- **No argument** → uncommitted changes: `git diff HEAD` plus `git ls-files --others --exclude-standard`. Nothing there → ask the user what to check, and wait.
- **File or folder** → whole target.
- **Commit** → its diff against its parent. **Range** → its diff. Reviewers read the files as they were at that commit (`git show <sha>:<path>`).

Leave out generated files, lock files and third-party code. List every remaining file and group all of them into parts.

More than 40 files → tell the user the number of files, parts and agents (2 per part, plus 2), and ask whether to go on or choose less. Wait for the answer.

Done when every file is in exactly one part or on the left-out list.

## 2. Review

Start these `general-purpose` agents in parallel, leaving `model` unset so they use this chat's model:

- **Two reviewers per part**, one with the order `lines first`, one with `design first`.
- **One cross-part reviewer**, when there are 2 or more parts, with the order `cross-part` and all the files.

Each prompt holds: the absolute path of [REVIEWER.md](REVIEWER.md) with "read it and follow it", the repo path, the target kind, the diff command or commit, the files, and the order. Reviewers work blind: leave other reviewers, the decisions file and your own opinion out of the prompt.

Done when every reviewer has returned a coverage table with a row for each of its files. A missing row → ask that reviewer for it with `SendMessage`.

## 3. Judge

No findings and no possible bugs from any reviewer → step 4.

Else start one `general-purpose` agent, `model` unset. Its prompt holds: the absolute path of [JUDGE.md](JUDGE.md) with "read it and follow it", the repo path, the target, the decisions file path, and every finding and possible bug, word for word. One judge sees all of them together; that is what stops one fix from fighting another.

Done when every finding is accounted for as an item, merged, dropped or a tie.

## 4. Report

Append the judge's ties to the decisions file (format below). Then print the result.

No items → `OK: <n> files checked, no design problems.`

Items → worst first, each like this:

````
**1. `src/billing/invoice.ts:42`: two jobs in one function** (SOLID: S)
Harm: a change to the email text can break the tax sum.

Before:
```ts
<short real code>
```
After:
```ts
<short code>
```
````

Then, when there are any: **Possible bugs** (one line each: file, line, what goes wrong) and **Left out** (files not checked, and why).

End with: `Reply "fix 1, 3", "fix all", or "reject 2: <reason>".`

Stop and wait. Code changes start only with the user's pick.

## 5. Fix the picked items

`reject` → add it to the decisions file. Items the user does not mention stay open and unsaved.

Run the gate once before any edit, so failures that were already there are known. Then, one picked item at a time, in the order the judge gave:

1. Take a save point.
2. Apply the item's fix as the judge described it, in the current files, keeping behaviour the same.
3. Run the gate. A new failure → repair once. Still failing → restore the save point and record the item as undone.

Then start one fresh **checker** agent: the REVIEWER.md path, the order `design first`, and as a diff target the diff between the first save point and the tree now (`git diff <first id> <new save id>`). It reviews only the fixed code.

- A finding that passes the judge's tests (read "The bar" and "The reversal test" in JUDGE.md) → repair once, run the gate, and send the repair to the same checker.
- Still a problem → undo that item's edits, run the gate, and record it as undone.

This is the only re-check; the run ends here.

Add each fix that stayed to the decisions file. Leave everything uncommitted.

Done when every picked item is fixed or undone. Tell the user: which are fixed, which are undone and why, and the gate result.

## Decisions file format

```
## 2026-01-31 · src/billing/invoice.ts · buildInvoice
- status: rejected            (fixed | rejected | tie)
- about: split into two functions (SOLID: S)
- why: the user wants the whole flow in one place
- code: `const total = sumLines(lines) + tax;`
```

`code` is 1–3 lines copied from the file as it is now, chosen because the decision depends on them. The entry is **live** while those lines are still in the file; after that it is history. For a `fixed` entry, copy the lines after the fix.
