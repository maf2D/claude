# Plan comment template

The first line is the marker; keep it exact. Fill every section. Mermaid and TypeScript blocks render on GitHub.

````markdown
<!-- issue-plan -->
## Plan

<one sentence: what this issue changes>

### 1. Actors

Who asks for changes to this code.

- **<Actor>**: <what they control>

### 2. Dictionary

What the words mean, as types. New and changed types only; mark changed fields with `// changed`.

```ts
type Employee = { payType: PayType; disposition: PayDisposition };
type PayType = Hourly | Salaried;
```

### 3. Model

Interfaces (I) and the classes behind them. Each box carries its owner actor's letter. NEW PATTERN pieces say so.

```mermaid
flowchart LR
  Employee --> PayType["PayType (I)"]
  PayType --> Hourly["HourlyPay · P"]
  PayType --> Salaried["SalariedPay · P"]
```

### 4. Use cases

One per user action, with its request type (plain data).

```ts
type AddHourlyEmployeeRequest = { name: string; hourlyRate: number };
class AddHourlyEmployeeUseCase implements UseCase<AddHourlyEmployeeRequest> {}
```

### 5. Add / Edit / Don't touch

- **Add**
  - `src/payroll/pay-types/hourly-pay.ts`: `HourlyPay implements PayType` (NEW PATTERN)
- **Edit**
  - `src/payroll/factory.ts`: one new case for `hourly`
- **Don't touch**
  - `src/payroll/employee.ts`, all other pay types

### 6. Test seams

Interfaces a test replaces with a fake.

- `EmployeeRepo`
````
