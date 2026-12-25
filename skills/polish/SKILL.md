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
- **Part**: closely related files that one reviewer checks together, such as a feature's modules, their tests and helpers. Fill it up to ~800 lines (whole files, `wc -l`) and at most 8 files. A file over 800 lines is a part alone.
- **Finding**: a possible problem from a reviewer. **Item**: a finding the judge kept; only items reach the user.
- **Decisions file**: what the user and the judge settled in earlier runs of this repo. Path: `~/.local/state/claude-polish/<slug>.md`, where the slug is `dirname "$(git rev-parse --path-format=absolute --git-common-dir)" | tr / -`.
- **Gate**: typecheck plus the tests for the touched files, with the commands the repo documents.
- **Save point**: a snapshot of the working tree. `scripts/savepoint.sh save` (in this skill's folder) prints an id; `scripts/savepoint.sh restore <id> <path>...` puts back only the paths you name, relative to the repo root. Name every file the fix changed, created or deleted; the user may be editing the others.

## 1. Pin the target

- **No argument** → uncommitted changes: `git diff HEAD` plus `git ls-files --others --exclude-standard`. Nothing there → ask the user what to check, and wait.
- **File or folder** → whole target.
- **Commit** → its diff against its parent. **Range** → its diff. Reviewers read the files as they were at that commit (`git show <sha>:<path>`).

Leave out generated files, lock files and third-party code. List every remaining file and group all of them into as few parts as the limits allow, keeping related files together.

More than 10 parts → tell the user the number of files, parts and agents (2 per part, plus up to 3: cross-part reviewer, judge, checker), and ask whether to go on or choose less. Wait for the answer.

Done when every file is in exactly one part or on the left-out list.

## 2. Review

Make a **report folder** outside the repo with `mktemp -d`. Start these `general-purpose` agents in parallel, leaving `model` unset so they use this chat's model:

- **Two reviewers per part**, one with the order `lines first`, one with `design first`.
- **One cross-part reviewer**, when there are 2 or more parts, with the order `cross-part` and all the files.

Each prompt holds: the absolute path of [REVIEWER.md](REVIEWER.md) with "read it and follow it", the repo path, the target kind, the diff command or commit, the files, the order, and the reviewer's own report file in the report folder, such as `part1-lines.md`. Reviewers work blind: leave other reviewers, the decisions file and your own opinion out of the prompt.

Done when every reviewer has written its report file and returned a coverage table with a row for each of its files. A missing row → ask that reviewer for it with `SendMessage`.

## 3. Judge

No findings and no possible bugs from any reviewer → step 4.

Else start one `general-purpose` agent, `model` unset. Its prompt holds: the absolute path of [JUDGE.md](JUDGE.md) with "read it and follow it", the repo path, the target, the decisions file path, and the path of the report folder. One judge sees all of them together; that is what stops one fix from fighting another.

Done when every finding is accounted for as an item, merged, dropped or a tie.

## 4. Report

Append the judge's ties to the decisions file (format below). Then print the result.

No items → `OK: <n> files checked, no design problems.`

Items → worst first, each like this:

````
**1. `src/billing/invoice.ts:42`: two jobs in one function** (SOLID: S)
Harm: a change to the email text can break the tax sum.
Needs: 2 (picking this one also fixes 2)

Before:
```ts
<short real code>
```
After:
```ts
<short code>
```
````

The `Needs` line is there only when the judge gave the item a `needs`.

Then, when there are any: **Possible bugs** (one line each: file, line, what goes wrong) and **Left out** (files not checked, and why).

End with: `Reply "fix 1, 3", "fix all", or "reject 2: <reason>".`

Stop and wait. Code changes start only with the user's pick.

## 5. Fix the picked items

`reject` → add it to the decisions file. A picked item brings the items it needs. When it needs an item the user rejected, ask which of the two they want, and wait before any edit. Items the user does not mention stay open and unsaved.

Run the gate once before any edit, so failures that were already there are known. Then, one picked item at a time, in the order the judge gave:

1. Take a save point.
2. Apply the item's fix as the judge described it, in the current files, keeping behaviour the same.
3. Run the gate. A new failure → repair once. Still failing → restore this item's files from the save point and record the item as undone.

An item that needs an undone item is undone too, with that as the reason.

Then start one fresh **checker** agent: the REVIEWER.md path, the order `design first`, and as a diff target the diff between the first save point and the tree now (`git diff <first id> <new save id>`). It reviews only the fixed code.

- A finding that repeats an item the user did not pick → leave the code as it is, and remind the user that the item is still open.
- Any other finding that passes every test in section 2 of [JUDGE.md](JUDGE.md), the decisions file included → repair once, run the gate, and send the repair to the same checker.
- Still a problem → from the save point taken before that item, restore the files of that item and of every later item, and record it as undone. Then apply the later items that stay again, in order, with their repairs, and run the gate after each.

This is the only re-check; the run ends here.

Add each fix that stayed to the decisions file. Then refresh the entries that were live before the fixes: where a fix changed an entry's `code` lines and the decision still applies, copy the lines again from the file as it is now, so the rejected item or tie stays settled. Leave everything uncommitted.

Done when every picked item is fixed or undone. Tell the user: which are fixed, which are undone and why, which items the checker found again but were not picked, and the gate result.

## Decisions file format

```
## 2026-01-31 · src/billing/invoice.ts · buildInvoice
- status: rejected            (fixed | rejected | tie)
- about: split into two functions (SOLID: S)
- why: the user wants the whole flow in one place
- code: `const total = sumLines(lines) + tax;`
```

`code` is 1–3 lines copied from the file as it is now, chosen because the decision depends on them. They decide whether the entry is still live (test 4 in JUDGE.md). For a `fixed` entry, copy the lines after the fix.
