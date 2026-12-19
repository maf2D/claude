# Classes

## One job

A class does one job: you can name it without "and", "manager" or "processor". Signs it hides a second class:
- more than ~7 private methods;
- a group of methods that use their own fields and none of the others';
- a short name is hard to find because the class does too much.

```ts
// BAD: reads the diff AND groups the result for display
class FileChange {
  classes(): ClassChange[] { return this.group(this.hits()); }
  private hits(): Hit[] { /* reads hunks */ }
  private addedHits(hunk: number[]): Hit[] { /* ... */ }
  private removedHits(hunk: number[]): Hit[] { /* ... */ }
  private group(hits: Hit[]): ClassChange[] { /* ... */ }
  private classChange(hit: Hit): ClassChange { /* ... */ }
  private addItem(change: ClassChange, item: Item) { /* ... */ }
  private sortByLine(changes: ClassChange[]) { /* ... */ }
}

// GOOD: one job each
class FileChange {
  hits(): Hit[] { /* reads hunks */ }
}

class ChangeTree {
  constructor(private hits: Hit[]) {}
  classes(): ClassChange[] { /* groups and sorts */ }
}
```

## Name raw arrays and tuples

An array read by index hides a class. Give the values names, and move the logic that reads them into that class.

```ts
// BAD: what is hunk[2]?
const [, oldCount, start, count] = hunk;
for (let line = start; line < start + count; line++) { /* ... */ }

// GOOD
class Hunk {
  constructor(readonly oldStart: number, readonly oldCount: number,
              readonly newStart: number, readonly newCount: number) {}

  addedLines(): number[] {
    return range(this.newStart, this.newCount);
  }
}

for (const line of hunk.addedLines()) { /* ... */ }
```

## Small classes, many files

Many small classes are easier to read than a few big ones: each file tells one story. Extract a class when it has a real name and its own data; a class that only wraps one function is noise.
