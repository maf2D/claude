---
name: implement-stepwise
description: "[mine] Implement like /implement, but stop at a checkpoint after each logical part so I can read the code."
disable-model-invocation: true
---

Follow [implement](../implement/SKILL.md) in full, with **checkpoints** added to its steps 3 and 4. I read the code as you write it, so each checkpoint is a wanted stop.

A **checkpoint** means: write the checkpoint message, end your turn, and wait for my reply.

On my reply, first stage the files of the part I just read (`git add <files>`), then apply my corrections, then build the next part. This keeps `git diff` equal to what I have not read yet: at each checkpoint it shows the new part plus the corrections.

## Where the checkpoints go

1. **Plan checkpoint**, after the Design step and before any code. Message: the parts in build order, one line each. One part is one acceptance criterion from the spec, built as one or more tdd slices. Split a criterion that needs more than about 150 changed lines into smaller parts; put shared groundwork (types, wiring) in the part that first needs it.
2. **Part checkpoint**, after each part: its tests are green and the check command has run. Message: the part message below.

3. **Overview checkpoint**, after my reply to the last part checkpoint, with its corrections applied and the check command green. Message: the overview message below.

The overview checkpoint comes before the code-review call. Start the review only after my reply to it.

## Part message

List the files in reading order. Give one line to every class (or module, component) this part added or changed, and one line to every method or function it added or changed: what it does, in plain words. Under each method or function, add a `called in` line: the caller and why it calls it. When this part has no caller yet, name the part that will add one. For a test file, give one line naming the behaviours tested.

```
Part 2 of 4: lock the account after 5 failed logins.

Read in this order:

src/auth/LoginAttemptTracker.ts (new)
  class LoginAttemptTracker — counts failed logins per user, in Redis.
    recordFailure(userId) — adds one failed try, starts the 15-minute window.
      called in AuthService.login, when the password is wrong.
    isLocked(userId) — true when the user has 5 or more failed tries.
      called in AuthService.login, to refuse the login before the password check.

src/auth/AuthService.ts (changed)
  class AuthService — checks the password and creates the session.
    login(email, password) — now asks isLocked first, and records each failure.
      called in LoginController.post, to handle the login form.

test/auth/LoginAttemptTracker.test.ts (new)
  Tests: locks on the 5th failure, unlocks after 15 minutes.

Check command: green.
Next: part 3, show the "account locked" error in the login form.
```

## Overview message

The overview shows the whole feature at class level; methods stay in the part messages. Start with `How it works`: two to four sentences that follow one request through the classes. Then give one entry to every class (or module, component) the feature added or changed, across all parts, in dependency order so each class is used by the next. Each entry has one line for what the class does, a `Helps with` line for its job in this feature, and `Used by` / `Uses` lines naming its neighbours. End with one `Tests` line naming the behaviours tested.

```
Feature overview: lock the account after 5 failed logins.

How it works:
  The login form sends email and password. AuthService asks the tracker
  if the user is locked. If locked, the form shows the "locked" error.

Classes:

LoginAttemptTracker (new) — counts failed logins per user, in Redis.
  Helps with: one place that knows the lock rule (5 tries, 15 minutes).
  Used by: AuthService.

AuthService (changed) — checks the password and creates the session.
  Helps with: refuses a locked user before the password check.
  Used by: LoginController. Uses: LoginAttemptTracker.

LoginController (changed) — handles the login form request.
  Helps with: turns the "locked" result into a 423 answer.
  Used by: the /login route. Uses: AuthService.

LoginForm (changed) — the login screen.
  Helps with: shows "account locked, try again in 15 minutes".
  Uses: the /login route.

Tests: lock on the 5th failure, unlock after 15 minutes, locked error in the form.
```
