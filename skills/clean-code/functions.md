# Functions

## One thing, one level

A function does one thing at one level of abstraction. Error handling is one thing too: a `try` body calls one function.

- Soft limit ~20 lines; hard limit ~40. Past the soft limit, look for a hidden second job and extract it.
- Extract only when the new function has a real name that says more than its body. A 2-line helper with a name that repeats the code is noise.
- A long function often hides a class or module: its local variables shared across sections are its fields.

## Arguments

- Max 3 positional args. More → one options object (Lua: one table).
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

Handle the edge cases first and return early, so the main path is flat. Prefer `find` / `some` / `every` / `filter` over loops with `break` or flags.
```ts
function discountFor(user: User | undefined): number {
  if (!user) return 0;
  if (!user.isMember) return 0;
  return user.years > 5 ? 0.2 : 0.1;
}
```

## Pure functions and command/query

- Prefer pure functions: the result depends only on the inputs. Use `const` / `local`, build new values with `map` / `filter` / `reduce`, keep inputs unchanged.
- Push side effects (IO, state, UI) to the edges and keep them few.
- A function either answers a question (query: returns a value, no side effects) or does something (command: has side effects, returns nothing or a status). Not both.

## Stepdown order

Read the file top to bottom like a story: abstract first, details below.

- Class: fields, then public methods, then private helpers right below the method that first calls them.
- Module: the exported function(s) first, then private helpers in the order they are called.

```lua
local M = {}
local create_buffer, show_in_float  -- forward-declare locals so helpers can live below

function M.open()                    -- public, abstract
  local buf = create_buffer()
  show_in_float(buf)
end

-- helpers below, in call order (assigns to the locals above)
function create_buffer() end
function show_in_float(buf) end

return M
```
