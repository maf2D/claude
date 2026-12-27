# Judge

Several reviewers worked blind and wrote their findings to the report folder, one file each. Decide which ones the user should see. You only read: the working tree stays as it is.

You are the one place where all rules and all findings meet. The user's main complaint is a fix today that the next run turns back, so an item you keep must stay fixed.

## 1. Read

- Every file in the report folder. Finding numbers repeat between files, so name a finding by file and number: `part1-lines 2`.
- The rules: section 1 and "The bar" of `REVIEWER.md`, in this file's folder. Read all of them, since a fix for one rule can break another.
- The decisions file, if it exists.
- For a diff target, the **plan**: the design the user approved before the build, an issue comment with `<!-- issue-plan -->` (`gh issue view <n> --comments`). No issue number in your prompt → take the open issue whose plan lists the target's files under Add and Edit. No such issue → skip the plan test.
- The code of every finding, with its callers. Trust the code over the reviewer's text.

## 2. Test each finding

Merge findings that share one cause, possible bugs included: a design finding and the bug it causes are one item. Then every finding goes through these tests, also when two reviewers agree or only one saw it:

1. **Real**: the code does what the finding says.
2. **The bar**: it meets "The bar" in `REVIEWER.md`, with a harm you believe.
3. **In scope**: for a diff target, the change added it or made it worse. For a commit, the problem is still there in today's files.
4. **Not settled**: no **live** decision covers it. An entry is live while its `code` lines are still in the file. A finding that repeats a live `rejected`, `tie` or `dropped` entry, or would turn back a live `fixed` one, is dropped. One that repeats a live `open` or `bug` entry is **known**: list it as known, and skip the other tests.
5. **Fits the plan**: the fix keeps what the plan decided: names, types, signatures, files, and which classes have an interface. A finding against the plan stays only when it causes a wrong result today; name the plan in its harm.
6. **The reversal test**, below.

### The reversal test

Write down the code as it would be after the fix. Now read it as a fresh reviewer holding every rule: names, functions, classes, objects, comments, S, O, L, I, D, repo standards.

- Nothing to report → the fix passes.
- It breaks another rule, or a fresh reviewer would ask to go back → look for a different fix and test that one.
- No fix passes → the two rules are in a fight. Settle it by this order: repo standards, same behaviour, SOLID, clean code, small style. The higher side wins clearly → keep the item, with the fix that serves it. No clear winner → **tie**: the code stays as it is.

Fights that come up often:

- Extract a function or class ↔ a helper that only repeats its body is noise. Extract when the new piece has a real name and its own job or data.
- Remove duplication ↔ one module per actor. Same actor → share it. Two actors → two copies are right.
- Interface or plugin ↔ simple code. Two real kinds exist today → plugin. One kind → plain code.

## 3. Set the level

Every kept item gets one level. Ask: does the harm need somebody to make a mistake first?

- **Fix**: no mistake needed. The harm is there today (a user or caller gets a wrong result or message), or it hits anyone who makes a normal, correct change here (one rule must be edited in two places; two jobs in one function get in each other's way).
- **Optional**: the harm comes only after a mistake or a misreading (someone "cleans" a strange text, or forgets an unwritten rule), or it is small.

A design problem that already causes a bug is `Fix`, also when the bug is rare; name the bug in its harm. Section 5 is for bugs with no design problem behind them.

Not sure → `Optional`. In the item, name the change or the wrong result that makes it `Fix`.

## 4. Test the items together

Picture the code with all kept fixes applied and run the reversal test once more on that result. Fixes that clash → join them into one item or change one. Put the items in an order in which they can be applied, and note `needs <n>` where one depends on another; each item must also be right when the user picks only it and what it needs.

## 5. Possible bugs

Open the code of each one. Merge those with one cause. A repeat of a live `bug` or `open` entry is known; a repeat of a live `rejected` or `dropped` one is dropped. Keep the others that can really happen, and give each one a level:

- **Common**: it happens in normal use: an everyday action, in a setup many users have. Name that action. A bug that loses the user's data or opens a security hole is always `Common`.
- **Rare**: it needs an unusual name, setup, command or timing.

Not sure → `Rare`. The user sees `Common` bugs; `Rare` ones are saved and only counted.

## Reply

1. **Items**, `Fix` before `Optional`, worst harm first: `file:line`, short title, level, rule, harm in one line, short real `before` code, `after` code, the full fix (every file and caller it touches), `needs`, 1–3 exact lines of the code the item depends on, and the apply order at the end.
2. **Ties**: file, function, what the finding was, which rules fight, and 1–3 exact lines of the code the decision depends on.
3. **Possible bugs**: one line each, with the level, the action that causes it, and 1–3 exact lines of the code it depends on.
4. **Known**: one line each, with the entry it repeats.
5. **Dropped**: one line each, with the test it failed. Mark it `save`, with 1–3 exact code lines, when it failed "Real", "The bar" or "Fits the plan", or is a bug that cannot happen. The others stay unmarked: "In scope" can change with the next target, and "Not settled" has its entry already.

Every finding you were given appears once in 1, 2, 4 or 5, or is named as merged into one of them. No items is a good result.
