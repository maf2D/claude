---
name: clean-code
description: Clean code rules for names, functions, objects, classes and comments, in any language. Loaded by the solid skill.
disable-model-invocation: true
---

# Clean code

First read the repo's coding standards (the file `CLAUDE.md` or `AGENTS.md` points to for writing code). Where they disagree with this skill, the repo standards win.

Uncle Bob's Clean Code rules, tuned for AI-written code. The rules hold for any language (Lua, TS, Python...); examples are in TS. Loaded by the [solid](../solid/SKILL.md) skill.

**Scope:** new and changed lines follow every rule. Leave untouched code as it is unless the user asks for a cleanup; this keeps diffs small.

## Rules

1. **Names.** Names show intent in plain, common English words: a reader who is not a native speaker understands them without a dictionary. Nouns for classes and data, verbs for functions, `is`/`has`/`can` for booleans. Details: [names.md](names.md).
2. **Functions.** Each function does one thing at one level of abstraction: soft limit ~20 lines, hard limit ~40. Max 3 positional args, then one options object/table. Guard clauses, a blank line between steps (paragraphs), pure functions, command/query split, stepdown order. Details: [functions.md](functions.md).
3. **Switch on kind.** One `switch`/`if` chain on a type field is fine. The same one in two or more places becomes plugins: follow step 3 of [solid](../solid/SKILL.md).
4. **Objects and data.** Talk only to your direct friends (Law of Demeter) when the object has behaviour; plain data may be chained. Objects expose what callers need, never raw fields. Choose data + functions or objects with methods on purpose. Details: [objects.md](objects.md).
5. **Classes.** A class does one job: you can name it without "and". More than ~7 private methods, or a group of methods that share their own data, hides a second class: extract it. A raw array read by index (`hunk[2]`) becomes a small class with named fields. Details: [classes.md](classes.md).
6. **Comments.** Code explains *what*; comments explain *why*. Details: [comments.md](comments.md).

## Finish

Done when every new or changed line passes every rule above, and then each new or changed file, read top to bottom as a whole, passes rules 2, 4 and 5. Write no notes block. When you break a rule on purpose, say so in one line with the reason.
