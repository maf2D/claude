# Names

## Show intent

A name tells why the thing exists and how it is used. Split a dense expression into named steps.
```ts
// BAD
const yy = Math.floor((12 * base.year + base.month + months - 1) / 12);

// GOOD
const monthsInBaseYear = 12 * base.year;
const baseMonths = monthsInBaseYear + base.month;
const resultMonths = baseMonths + monthsToAdd;
const resultYear = Math.floor(resultMonths / 12);
```

## Simple words

Use the common English word. If a word needs a dictionary, pick a simpler one. Domain words stay as they are (`invoice`, `buffer`, `extmark`).

| BAD | GOOD |
| --- | --- |
| `retrieveEnumeratedUsers` | `getUsers` |
| `commenceSync` | `startSync` |
| `ameliorateScore` | `improveScore` |
| `isUtilizable` | `canUse` |

## Honest and pronounceable

- The name matches what the thing does: `getMonths()` returns months, not month names; `userList` is a list.
- You can say it out loud: `year`, not `getYYYY`; `paymentCount`, not `PC_GWDA`.
- No type prefixes or encodings: `Account`, not `IAccount` / `CAccount` / `strName`.

## Parts of speech

- Classes, types, variables → nouns: `Account`, `MessageParser`, `price`.
- Functions and methods → verbs: `postPayment`, `parseMessage`.
- Booleans → `is` / `has` / `can`: `isEmpty`, `hasAccess`, `canRetry`.
- Enum values → adjectives or states: `Color.Red`, `Status.Pending`.
- Name the concept, not a vague role: replace `Manager`, `Processor`, `Data`, `Info` with what it really is (`PaymentQueue`, `UserProfile`).
- A function does one thing its name says: `set(name, value)` throws on failure; `isSet(name)` answers the question. Not `if (set(...))`.

## Length follows scope

- Variables: short scope → short name; long scope → long name. `i`, `e` are fine in a 3-line loop; a module-level value needs a full name.
- Functions and classes: the opposite. Wide, public use → short, general name (`serve`, `Account`). Narrow, private use → longer, exact name (`tryProcessInstructions`, `SavingsAccount`).

```lua
-- short scope, short name
for _, w in ipairs(vim.api.nvim_list_wins()) do close_if_floating(w) end
```
