# L — keep promises

```ts
// Square is a rectangle in math, not in code (setters break).
// Share only what both can promise:
interface Shape { area(): number; }
class Rectangle implements Shape {
  constructor(readonly width: number, readonly height: number) {}
  area() { return this.width * this.height; }
}
class Square implements Shape {
  constructor(readonly size: number) {}
  area() { return this.size ** 2; }
}

// Array params: Dog[] passes as Animal[], so the function can push a Cat into it.
// tsc --strict is silent; the crash comes later, when code calls dog.bark() on the Cat.
function feedAll(animals: readonly Animal[]) {}

// Generics: a handler for a narrow input is not a handler for the wide one.
// Method params are bivariant, so tsc --strict accepts this; the crash comes when
// a caller passes a plain AddEmployeeRequest and r.hourlyRate is undefined.
interface UseCase<R> { execute(req: R): Promise<void>; }
const add: UseCase<AddEmployeeRequest> = new AddHourlyEmployeeUseCase();   // only takes AddHourlyEmployeeRequest
// Fix: one entry per kind that builds its own input and runs its own handler,
// so no caller can pair the wrong input with the wrong handler (see payroll.md).
```

Smells: `throw new Error("not supported")` in an implemented method · `instanceof` / `type ===` outside the one place that lists all kinds (a factory, a namer like `ExpenseReportNamer`, `main.ts`) · a wrapper component that drops native props · a test fake that behaves differently from the real thing.
