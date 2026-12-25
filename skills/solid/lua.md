# SOLID in Lua

Lua has no interfaces, no type checker and no type-only imports. Map each tool:

| TypeScript | Lua |
|---|---|
| `interface` | a table of functions; write it down as a LuaLS `---@class` in the policy module |
| `implements` | duck typing: the table just has those functions |
| `import` (source dependency) | `require` |
| `import type` | nothing: the detail module does not `require` the policy at all |
| `Pick<T, ...>` / narrow props | pass only the fields or functions used |
| `main.ts` | `main.lua` / `init.lua`: the only file that `require`s policy and details together |
| `readonly T[]` | does not apply (no type checker) |

## S — one module per actor

```lua
-- payroll/calculate_pay.lua        (Policy)
local M = {}
function M.calculate_pay(employee) --[[ ... ]] end
return M

-- reports/describe_employee.lua    (Operations)
-- db/employee_repository.lua       (Architecture)
```

## O — one table per kind, when an `if kind ==` chain repeats in two or more places

```lua
---@class Notifier
---@field send fun(self: Notifier, message: string)

local EmailNotifier = {}
EmailNotifier.__index = EmailNotifier
function EmailNotifier.new(address) return setmetatable({ address = address }, EmailNotifier) end
function EmailNotifier:send(message) --[[ ... ]] end

local NullNotifier = { send = function(self, message) end }   -- Null Object: replaces a repeated `if notifier then`

-- factory: the only place that lists all kinds
local by_kind = { email = EmailNotifier.new, sms = SmsNotifier.new }
local function make_notifier(cfg)
  local make = by_kind[cfg.kind]
  return make and make(cfg.target) or NullNotifier
end
```

## D — policy never `require`s a detail

```lua
-- orders/place_order.lua   (policy: owns the port, requires nothing from db/)
---@class OrderRepo
---@field save fun(self: OrderRepo, order: table)

---@param repo OrderRepo
return function(repo)
  return function(cart) repo:save(create_order(cart)) end
end

-- db/postgres_order_repo.lua   (detail: just has a `save` method)

-- main.lua
local place_order = require("orders.place_order")(require("db.postgres_order_repo").new(conn))
```

Inject dependencies as arguments. Swapping `package.loaded[...]` in tests is backwards coupling: inject a fake instead.

## I — take only what you use

```lua
local function greeting(name) return "Hi, " .. name end   -- not greeting(user)

---@param ctx { payments: PaymentGateway, logger: Logger }
local function charge_customer(ctx, customer_id, amount) end
charge_customer({ payments = fake_payments, logger = silent_logger }, "cus_1", 500)
```

## L — keep promises

- A "subclass" made with `setmetatable(t, { __index = Base })` must keep every method working. `error("not supported")` in an override is the smell.
- **Fakes use the same call style as the real thing.** If callers write `repo:save(x)`, the fake defines `function fake:save(x)` (or `fake.save(self, x)`). `function fake.save(x)` silently gets the repo as `x`.
- Return the same error shape as the real one: `nil, err` vs `error(...)`. Choose one per port and keep it in every implementation.

## Lua traps that break the design

- A missing `local` creates a global: hidden coupling between modules. Every name is `local`.
- Module-level state lives in the `require` cache, so it is a shared singleton across callers and tests. Keep state in objects made by `new`, wired in `main.lua`.
