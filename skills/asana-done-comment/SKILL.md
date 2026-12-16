---
name: asana-done-comment
description: Write a "Done: …" comment for an Asana task, show it in the chat, and post it after you approve.
argument-hint: "[task link or name]"
disable-model-invocation: true
---

# Asana Done Comment

Tell the team, in a **release note** of one to three sentences, what now works because of this task. The readers are the PM and the client side, not code reviewers. Asana tools cannot edit or delete a comment, so nothing is posted until the user approves the **draft**.

## 1. Find the task

Use the link or name in the arguments. With no arguments, match the work in this conversation and the current branch against the user's open tasks (`search_tasks` with `assignee_any=me`, `completed=false`). If two tasks fit, or none does, ask which one.

Done when you hold one task GID.

## 2. Learn what is done

Read the task with `get_task` (`opt_fields=name,html_notes,permalink_url`, comments included). Then read the work itself: this conversation, the linked GitHub issue or PR, the commits.

Sort every point the task asks for, and every feature the work added, into one of two groups:

- **Done**: a person can use it in the app today. Find the screen or button in the code; an API route alone is not enough.
- **Later**: asked for in the task, but missing or API-only. Note the reason.

Leave out what an earlier comment already reported.

Done when every point of the task is in a group.

## 3. Show the draft

Show the task name and link, then the exact comment text in a code block:

```
Done: <what people can now do, in business words>.

Later: <what is missing>. <Why, in one short sentence>.
```

- Write `Later:` only when that group has something in it. Add a `Question:` paragraph only when the team must decide something.
- Name who can do it (staff, an organisation, a buyer) and what happens, in the task's own words.
- Keep to behaviour: tests, PRs, file names and click-by-click steps stay out. On a maintenance task with nothing to see in the app, say what changed and give the PR numbers.

Two posted comments to match:

> Done: a project's plan can now be cancelled, and the cancel can be undone before the billing period ends. The plan can also be switched between Starter and Premium. An upgrade starts right away, and a downgrade starts at the next billing date.

> Done: a new organisation picks a plan at sign-up, and its first project starts with a 14-day free trial of that plan. When the trial ends, Stripe charges the card and the organisation moves from trial to active. Staff can set a trial's end date or add 7 days from the Operator console.
>
> Later: changing a project's plan during the trial. There is no project page yet, so there is no button to change the plan.

If the work is not merged yet, say so under the draft, outside the comment. End by asking whether to post it to that task.

After each change the user asks for, show the full draft again. Done when the user approves this exact text.

## 4. Post

Post the approved text unchanged with `add_comment`, using `text`. Leave the task's status, section and assignee as they are. Reply with the task link.
