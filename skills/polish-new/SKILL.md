---
name: polish-new
description: "[mine] Check the design of uncommitted changes, a file, a folder or a commit against SOLID, clean code and common sense. Reports first, fixes only what you pick."
disable-model-invocation: true
argument-hint: "[file | folder | commit | range]"
---

Judge whether the code's design is **OK**. "OK" is a full, successful result: most good code gets it.

You are the **coordinator**. Reviewers find, one judge decides, you talk to the user and apply the fixes they pick. The user is not a native English speaker: plain words, short sentences.

## Terms

- **Target**: the code under check. A **diff target** (uncommitted changes, commit, range) is judged on what the change added or made worse. A **whole target** (file, folder) is judged on everything in it.
- **Part**: closely related files that one reviewer checks together, such as a feature's modules and helpers. Fill it up to ~1200 lines (whole files, `wc -l`), with any number of files. A file over 1200 lines is a part alone.
- **Finding**: a possible problem from a reviewer. **Item**: a finding the judge kept; only items reach the user. Each has a **level**, `Fix` or `Optional`, set by the judge.
- **Decisions file**: the memory between runs of this repo: what was settled, and what is still open. An entry is **live** while its `code` lines are still in the file. Path: `~/.local/state/claude-polish/<slug>.md`, where the slug is `dirname "$(git rev-parse --path-format=absolute --git-common-dir)" | tr / -`.
- **Gate**: typecheck plus the tests for the touched files, with the commands the repo documents.
- **Save point**: a snapshot of the working tree. `scripts/savepoint.sh save` (in this skill's folder) prints an id; `scripts/savepoint.sh restore <id> <path>...` puts back only the paths you name, relative to the repo root. Name every file the fix changed, created or deleted; the user may be editing the others.

## 1. Pin the target

- **No argument** → uncommitted changes: `git diff HEAD` plus `git ls-files --others --exclude-standard`. Nothing there → ask the user what to check, and wait.
- **File or folder** → whole target.
- **Commit** → its diff against its parent. **Range** → its diff. Reviewers read the files as they were at that commit (`git show <sha>:<path>`).

Leave out generated files, lock files and third-party code. Leave out tests (with their helpers) and docs too, unless the user asks for them ("with tests", "with docs") or the target holds nothing else. List every remaining file and group all of them into as few parts as the limits allow, keeping related files together.

More than 10 parts → tell the user the number of files, parts and agents (2 per part, plus up to 3: cross-part reviewer, judge, checker), and ask whether to go on or choose less. Wait for the answer.

Done when every file is in exactly one part or on the left-out list.

## 2. Review

Make a **report folder** outside the repo with `mktemp -d`. Start these `general-purpose` agents in parallel, leaving `model` unset so they use this chat's model:

- **Two reviewers per part**, one with the order `lines first`, one with `design first`.
- **One cross-part reviewer**, when there are 2 or more parts or 5 or more files, with the order `cross-part` and all the files.

Each prompt holds: the absolute path of [REVIEWER.md](REVIEWER.md) with "read it and follow it", the repo path, the target kind, the diff command or commit, the files, the order, and the reviewer's own report file in the report folder, such as `part1-lines.md`. Reviewers work blind: leave other reviewers, the decisions file and your own opinion out of the prompt.

Done when every reviewer has written its report file and returned a coverage table with a row for each of its files. A missing row → ask that reviewer for it with `SendMessage`.

## 3. Judge

No findings and no possible bugs from any reviewer → step 4.

Else start one `general-purpose` agent, `model` unset. Its prompt holds: the absolute path of [JUDGE.md](JUDGE.md) with "read it and follow it", the repo path, the target, the decisions file path, the path of the report folder, and the issue number, if the user, this chat or the branch name gives one. One judge sees all of them together; that is what stops one fix from fighting another.

Done when every finding is accounted for as an item, known, merged, dropped or a tie, and every possible bug as kept, known, merged or dropped.

## 4. Report

First collect the **known** entries: every live `open` or `bug` entry for the target's files that was in the decisions file before this run, also when no reviewer found it again.

Then save this run to the decisions file (format below), before the user answers, since they may never answer: new items as `open`, new possible bugs as `bug` with the level from the judge, `Common` or `Rare`, ties as `tie`, and the dropped findings the judge marked `save` as `dropped`.

Then print the result, in this order, with the bold names as titles. Leave out empty parts.

1. **Verdict.** No `Fix` item, new or known → `OK: <n> files checked, nothing that must be fixed.` Else → `<n> files checked, <n> to fix.`
2. **Fix**: the new `Fix` items, worst first, in the item format below.
3. **Optional**: the new `Optional` items, in the same format. Say that the code is fine without them.
4. **Possible bugs**: the new `Common` ones, one line each: file, line, what the user does, what goes wrong.
5. **Still open: polish can fix**: one line per known `open` entry: number, file, level, what it is about.
6. **Still open: bugs for a separate task**: one line per known `Common` bug: file, what it is about.
7. **Rare bugs (hidden)**: only the count of live `Rare` bugs for the target's files, new and known: `<n> rare bugs saved in <decisions file path>.`
8. **Left out**: files not checked, and why.

Number the items in one row through Fix, Optional and the known `open` entries, so each can be picked by number. Bugs have no number: they change behaviour, so they are a separate task.

The item format:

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

When the verdict is OK, add the **done line**: `Done: no need to run polish on this again until the code changes.`

When there are numbered items, end with: `Reply "fix 1, 3", "fix all" (only level Fix), or "reject 2: <reason>".` Offer "fix all" only when there is a `Fix` item. `fix all` means every `Fix` item, new and known; `Optional` items are picked by number.

Stop and wait. Code changes start only with the user's pick.

## 5. Fix the picked items

`reject` → change its entry to `rejected`, with the user's reason. A picked item brings the items it needs. When it needs an item the user rejected, ask which of the two they want, and wait before any edit. Items the user does not mention stay `open` in the decisions file. For a picked known item, work out the full fix from its entry and the current code.

Run the gate once before any edit, so failures that were already there are known. Then, one picked item at a time, in the order the judge gave:

1. Take a save point.
2. Apply the item's fix as the judge described it, in the current files. Behaviour stays the same, except for a wrong result the item names.
3. Run the gate. A new failure → repair once. Still failing → restore this item's files from the save point and record the item as undone.

An item that needs an undone item is undone too, with that as the reason.

Then start one fresh **checker** agent: the REVIEWER.md path, the order `design first`, and as a diff target the diff between the first save point and the tree now (`git diff <first id> <new save id>`). It reviews only the fixed code.

- A finding that repeats an item the user did not pick → leave the code as it is, and remind the user that the item is still open.
- Any other finding that passes every test in section 2 of [JUDGE.md](JUDGE.md), the decisions file included → repair once, run the gate, and send the repair to the same checker.
- Still a problem → from the save point taken before that item, restore the files of that item and of every later item, and record it as undone. Then apply the later items that stay again, in order, with their repairs, and run the gate after each.

Possible bugs from the checker → sort and save them by section 5 of [JUDGE.md](JUDGE.md); show the new `Common` ones, count the `Rare` ones.

This is the only re-check; the run ends here.

For each fix that stayed, change its entry to `fixed`. An undone item stays `open`, with the reason in `why`. Delete an `open` or `bug` entry that a fix also solved. Then refresh the entries that were live before the fixes: where a fix changed an entry's `code` lines and the decision still applies, copy the lines again from the file as it is now, so the entry stays live. Leave everything uncommitted.

Done when every picked item is fixed or undone. Tell the user: which are fixed, which are undone and why, which items the checker found again but were not picked, and the gate result. End with the done line; when `Fix` items are still open, say how many, and that they are saved.

## Decisions file format

```
## 2026-01-31 · src/billing/invoice.ts · buildInvoice
- status: rejected            (fixed | rejected | tie | open | bug | dropped)
- level: Optional             (open: Fix | Optional; bug: Common | Rare)
- about: split into two functions (SOLID: S)
- why: the user wants the whole flow in one place
- fix: move the email text to `invoiceEmail`   (only for open)
- code: `const total = sumLines(lines) + tax;`
```

`code` is 1–3 lines copied from the file as it is now, chosen because the decision depends on them. For a `fixed` entry, copy the lines after the fix.

For `open` and `bug`, `why` is the harm. For `dropped`, it is the reason the judge gave. One problem has one entry: when its status changes, edit that entry. An entry that is no longer live is history; a new finding there gets a new entry.
