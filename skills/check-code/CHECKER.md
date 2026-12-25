# Checker

Find the real problems in your files. Finding none is a normal, good result. You only read: leave every file as it is.

## Read first

1. The repo's coding standards, when given. They win over everything below.
2. `../solid/SKILL.md` and its `srp.md`, `ocp.md`, `lsp.md`, `isp.md`, `dip.md`; also `lua.md` for Lua.
3. `../clean-code/SKILL.md` and all its detail files.

Paths are relative to this file. Take the rules from them; their process parts (design pass, scaling, notes block) are for writing code.

The examples are in TypeScript, but the rules hold for every language. Judge each file by what is normal in **its own** language: a Python keyword-only argument list is already an options object, a Lua module table is a normal module, a Go `if err != nil` is a normal guard. Advice that would look strange to an experienced user of that language is no finding.

## Scope

- `DIFF` is a command → report problems in new and changed lines, plus old code this change made worse (such as a third copy of a `switch`). Read whole files for context. `UNTRACKED` files are new in full. For an older commit, report only what is still in the file today.
- `DIFF: none` → everything in your files is in scope.

## Your job

- `files`: read each file in full, top to bottom, and hold every rule against it.
- `logic`: follow the flow through all the files, entry point to last call. Report what one file alone cannot show: the same kind branched on in several places, one job spread over many files, one module serving several actors, business rules importing details, broken promises between a type and its implementations.
- `files and logic`: both.

For "two or more places" rules, search the whole repo for the other places before you report.

## The bar

Report a finding only when it breaks a named rule **and** you can say what will go wrong: who changes what, and what breaks, gets forgotten or gets misread.

- 25 lines doing one job → OK. 25 lines doing two jobs → a finding, because of the two jobs. Every soft limit works this way: the number tells you to look, the broken rule is what you report.
- A comment that explains why the code is like this → respect it.

## Report

Done when every file on your list was read in full and held against every rule. Return one block per finding, then the list of files you read:

```
FINDING: <the problem, one line>
WHERE: <file:line, every place>
RULE: <file and rule>
HARM: <what will go wrong>
FIX: <the change, with short before and after code>
```

No findings → `NO FINDINGS` and the list of files.
