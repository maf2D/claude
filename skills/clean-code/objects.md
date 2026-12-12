# Objects and data

## Law of Demeter

A method talks only to its direct friends: its arguments, objects it creates, its own fields, and globals. It asks a friend to do the work instead of reaching through it.
```ts
// BAD: reaches through two objects
order.getCustomer().getWallet().charge(total);

// GOOD: tell the friend what you need
order.chargeCustomer(total);
```

Chains are fine on:
- plain data (DTOs, config, props, Lua tables used as records): `user.address.city`, `opts.window.border`;
- fluent APIs that return the same kind of thing: `items.filter().map()`, query builders, schema builders.

## Hide internals

An object exposes what callers need, in words that fit every variant. Raw fields lock all callers to one implementation.
```ts
// BAD: only works for gas cars
interface Car { getGallonsOfGas(): number }

// GOOD: works for GasCar, ElectricCar, HydrogenCar
interface Car { getPercentFuel(): number }
```
A getter/setter for every field is still exposing the field.

## Data or objects: choose on purpose

| Data + functions | Objects with methods |
| --- | --- |
| public fields, no behaviour | private fields, public methods |
| adding a new **function** is easy | adding a new **kind** is easy |
| adding a new **kind** touches every function | adding a new **function** touches every kind |

- The set of kinds will grow (pay types, file formats, notifiers) → objects / plugins (see [solid O](../solid/ocp.md)).
- The set of operations will grow over fixed kinds (reports over a stable record) → plain data + functions.
- Keep each one pure: a data record holds no hidden logic; an object exposes no raw fields.
