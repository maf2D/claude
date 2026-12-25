# Functions

## One thing, one level

A function does one thing at one level of abstraction. Error handling is one thing too: a `try` body calls one function.

- Soft limit ~20 lines; hard limit ~40. Past the soft limit, look for a hidden second job and extract it.
- Extract only when the new function has a real name that says more than its body. A 2-line helper with a name that repeats the code is noise.
- A long function often hides a class or module: its local variables shared across sections are its fields.

## Arguments

- Max 3 positional args. More → one options object holding only the values the function uses. Use the language's own form: a table in Lua, keyword-only args or a dataclass in Python, a params struct in Go.
- A boolean that switches behaviour means two functions: `render(page, true)` → `renderForPrint(page)` and `renderForScreen(page)`. Booleans as plain data inside an options object are fine (`{ visible: true }`).
- Optional means optional: leave the field out. A `null` / `nil` passed to mean "skip this step" is a hidden boolean; split the function.
- Return results; leave arguments unchanged (no output args).

```ts
// BAD
createWindow(buf, 80, 20, true, null, "rounded");

// GOOD
createWindow(buf, { width: 80, height: 20, border: "rounded" });
```

## Guard clauses

Handle the edge cases first and return early, so the main path is flat. An empty check repeated in two or more places may want a Null Object: step 3 of [solid](../solid/SKILL.md). Prefer `find` / `some` / `every` / `filter` over loops with `break` or flags.
```ts
function discountFor(user: User | undefined): number {
  if (!user) return 0;
  if (!user.isMember) return 0;
  return user.years > 5 ? 0.2 : 0.1;
}
```

## Paragraphs

Write a function body, tests included, in **paragraphs**: the lines of one small step sit together, and one blank line separates it from the next step.

- A value and its guard are one paragraph; the blank line goes after the guard.
- A body with a single step, usually 2-3 lines, is one paragraph.
- A test reads as setup, action, check.
- More than ~4 paragraphs hints at a hidden second job: look for a function to extract.

```ts
const user = await findUser(id);
if (!user) return;

const total = sumPrices(user.cart);
const discount = discountFor(user);

await charge(user, total - discount);
```

## Pure functions and command/query

- Prefer pure functions: the result depends only on the inputs. Use `const` / `local`, build new values with `map` / `filter` / `reduce`, keep inputs unchanged.
- Push side effects (IO, state, UI) to the edges and keep them few.
- A function either answers a question (query: returns a value, no side effects) or does something (command: has side effects, returns nothing or a status). Not both.

## Stepdown order

Read the file top to bottom like a story: abstract first, details below.

- Class: fields, then public methods, then private helpers right below the method that first calls them.
- Module: the exported function(s) first, then private helpers in the order they are called.
