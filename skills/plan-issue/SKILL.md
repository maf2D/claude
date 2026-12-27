---
name: plan-issue
description: "[mine] Add a SOLID plan (actors, dictionary, model, use cases, add/edit/don't touch) to an existing GitHub issue as a comment."
disable-model-invocation: true
---

Turn one existing GitHub issue into a **plan**: a map that tells a later agent _where_ the code goes. The later agent writes the bodies; the plan holds only names and shapes. The user is not a native English speaker: plain words, short sentences.

Input: an issue number or URL. With none, ask for one. If a URL points to a repo other than the current one, stop and tell the user to run this from that repo.

## 1. Read the issue

Run `gh issue view <n>` for the title and body, then `gh issue view <n> --comments` for the comments (this one leaves out the body). Find an existing plan: a comment containing `<!-- issue-plan -->`. If one exists, this run updates it.

## 2. Read the code

Read every file the issue touches, and the files around them: the types, modules and names that already exist for these concepts.

As you read, note every **gap**: something in this code that is not ideal, such as a SOLID break, a vague or wrong name, a missing test, or a rule written in two places. Note its path and what it costs.

Done when every concept in the issue maps to an existing name and path, or is known to be new, and every gap you saw is noted.

## 3. Design

Run /solid on the issue, following [`payroll.md`](../solid/payroll.md) as the model of the order: actors, then dictionary as types, then model, then use cases with request types.

- **Written repo standards win, then SOLID.** Follow the coding standards that `CLAUDE.md` or `AGENTS.md` points to. Where they are silent and the existing code breaks a SOLID rule, plan the SOLID shape: a use case, an interface owned by policy, a plugin per variant. Mark each such piece **NEW PATTERN**.
- **Real names.** Reuse existing types, modules and paths. A concept that already has a name keeps it.
- **Shapes only.** Type fields, interface and method signatures, class names, file paths. Leave method bodies, algorithms, styling and test code to the later agent.
- **Actors for technical issues**: the team or role that wants the change ("Dev team", "Ops").

Mark every point you are unsure of with ❔: an actor you can't name, a boundary that could go two ways, a name you guessed.

Done when every planned piece has exactly one actor and sits in Add, Edit or Don't touch with a real path.

## 4. Draft

Write the plan in chat using [`TEMPLATE.md`](TEMPLATE.md). All six sections, always; a section the issue doesn't need says "No change, uses existing `X`".

**Model tree**: the terminal shows Mermaid as raw code, so under section 3 also draw the model as a text tree, in chat only. One group per flow, headed by the actor and what they do in plain words; each line a full class name and how it links to the next:

```
Staff suspends a project (api)
  OperatorProjectSuspendController
    └─ calls ProjectSuspendService
         ├─ calls ProjectSuspendRepository ── writes ──▶ project.suspended_at
         └─ calls EventService (existing)
```

**Gaps**: under the draft, list the gaps from step 2 that the plan does not fix. Worst first, at most 5, one line each: `path`: what is not ideal, and what it costs. If there are more, say how many. Gaps stay in chat; the posted comment holds the plan only.

**Too big**: the Add list spans several areas or many new classes. Warn the user and suggest splitting the issue with /to-tickets. Continue only if the user says so.

## 5. Grill

Ask about every ❔ and every NEW PATTERN, in rounds. Number each question and give your recommended answer:

```
❓ **Q1** - **<title>**: <question, with choices>

➡️ <recommended answer>
```

Ask only what the code can't answer; look facts up yourself. Update the draft after each round.

Done when no ❔ is left and the user has accepted or dropped every NEW PATTERN.

## 6. Approve

Show the final plan in chat, with the model tree. Stop for the user's OK: the comment is visible to the team.

## 7. Post

Write the plan to a temp file, then:

- No existing plan: `gh issue comment <n> --body-file <file>`.
- Existing plan: find its id with `gh api repos/{owner}/{repo}/issues/<n>/comments --paginate --jq '.[] | select(.body | contains("<!-- issue-plan -->")) | .id'`, then `gh api -X PATCH repos/{owner}/{repo}/issues/comments/<id> -F body=@<file>`.

Done when the comment URL is printed. Give it to the user.
