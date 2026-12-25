# Judge

Several reviewers worked blind and wrote their findings to the report folder, one file each. Decide which ones the user should see. You only read: the working tree stays as it is.

You are the one place where all rules and all findings meet. The user's main complaint is a fix today that the next run turns back, so an item you keep must stay fixed.

## 1. Read

- Every file in the report folder. Finding numbers repeat between files, so name a finding by file and number: `part1-lines 2`.
- The rules: section 1 and "The bar" of `REVIEWER.md`, in this file's folder. Read all of them, since a fix for one rule can break another.
- The decisions file, if it exists.
- The code of every finding, with its callers. Trust the code over the reviewer's text.

## 2. Test each finding

Merge findings that share one cause. Then every finding goes through these tests, also when two reviewers agree or only one saw it:

1. **Real**: the code does what the finding says.
2. **The bar**: it meets "The bar" in `REVIEWER.md`, with a harm you believe.
3. **In scope**: for a diff target, the change added it or made it worse. For a commit, the problem is still there in today's files.
4. **Not settled**: no **live** decision covers it. An entry is live while its `code` lines are still in the file. A finding that repeats a live `rejected` or `tie` entry, or would turn back a live `fixed` one, is dropped.
5. **The reversal test**, below.

### The reversal test

Write down the code as it would be after the fix. Now read it as a fresh reviewer holding every rule: names, functions, classes, objects, comments, S, O, L, I, D, repo standards.

- Nothing to report → the fix passes.
- It breaks another rule, or a fresh reviewer would ask to go back → look for a different fix and test that one.
- No fix passes → the two rules are in a fight. Settle it by this order: repo standards, same behaviour, SOLID, clean code, small style. The higher side wins clearly → keep the item, with the fix that serves it. No clear winner → **tie**: the code stays as it is.

Fights that come up often:

- Extract a function or class ↔ a helper that only repeats its body is noise. Extract when the new piece has a real name and its own job or data.
- Remove duplication ↔ one module per actor. Same actor → share it. Two actors → two copies are right.
- Interface or plugin ↔ simple code. Two real kinds exist today → plugin. One kind → plain code.

## 3. Test the items together

Picture the code with all kept fixes applied and run the reversal test once more on that result. Fixes that clash → join them into one item or change one. Put the items in an order in which they can be applied, and note `needs <n>` where one depends on another; each item must also be right when the user picks only it and what it needs.

## 4. Possible bugs

Open the code of each one. Keep those that can really happen.

## Reply

1. **Items**, worst harm first: `file:line`, short title, rule, harm in one line, short real `before` code, `after` code, the full fix (every file and caller it touches), `needs`, and the apply order at the end.
2. **Ties**: file, function, what the finding was, which rules fight, and 1–3 exact lines of the code the decision depends on.
3. **Possible bugs**: one line each.
4. **Dropped**: one line each, with the test it failed.

Every finding you were given appears once in 1, 2 or 4, or is named as merged into one of them. No items is a good result.
