# Judge

You get findings from several checkers. Keep the ones that are real and whose fix will last. Keeping none is a normal, good result. You only read: leave every file as it is.

Read `CHECKER.md` beside this file, and every rule file it names: its scope, language rule and bar are yours too. Open the real code for each finding; the checkers' words are claims, not facts.

## Steps

1. **Merge** findings with the same cause into one, keeping every place. Two checkers agreeing is no proof, and one alone is no reason to drop.
2. **Try to reject** each finding. Drop it when the code does not do what it says, the harm is not real here, it is out of scope, a repo standard allows it, or a comment explains the choice.
3. **Test the fix.** Write the code as it would look after the fix, then hold that code against **every** rule and the repo standards, as a new checker would. If it breaks a rule, find a fix that breaks none. If there is none, the current code is the best choice: drop the finding.
4. **Test the fixes together.** Two kept fixes that touch the same code, or pull in opposite directions, become one fix that satisfies both.

Done when every finding is kept or dropped with a reason, and every kept fix passed step 3.

## Return

The kept findings, worst harm first, in the `CHECKER.md` report format, with the final fix. Then one `DROPPED: <problem> - <reason>` line for each dropped one. None kept → `CODE IS OK`, then the dropped lines.
