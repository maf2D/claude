# Comments

Code explains *what*; a comment explains *why*. Comments are rare because the names and small functions already tell the story, and every comment can go stale when code changes.

## Write a comment for

- **Why**: a reason the code cannot show (a business rule, a workaround for a bug, a chosen trade-off).
- **Warnings**: "slow on large files", "not thread-safe", "order matters".
- **Formats**: what a regex or date pattern matches.
- **TODO**: with the reason or ticket.
- **Public API docs** (JSDoc, LuaLS `---@param`): for exported functions.
- **Legal headers** when the project needs them.

```ts
// Stripe retries webhooks for 3 days; dedupe by event id.
if (await seen(event.id)) return;
```

## Instead of other comments

- A comment that repeats the code → delete it; improve the name if the code was unclear.
- A comment that labels a section of a long function → extract that section into a named function.
- Commented-out code → delete it; git keeps the history.
- A change note ("added X", "fixed Y", "new:") → put it in the commit message.
