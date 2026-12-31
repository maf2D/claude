---
name: implement-with-test-review
description: "[mine] Implement like /implement, but stop at each seam: before it for my review of the test list, after it for my review of the tests and code."
disable-model-invocation: true
---

Follow every step of [implement](../implement/SKILL.md), with one change to its build step: each seam has two **seam stops**. The /tdd loop itself runs unchanged, one test at a time.

Work through the confirmed seams one at a time. For each seam:

1. **Test list stop.** Write the seam's **test list**: one plain sentence per behavior you will test, in the order you will build them, with no test code yet. End your turn and show me the list. Wait for my reply; when I ask for a change, change the list and show it again.
2. Run the /tdd loop through the approved test list. When a cycle teaches you the list is wrong, change the list and note the change for the next stop.
3. **Review stop.** End your turn and show me the seam's name, every test written with its code, the green output, and each change to the test list with its reason. Wait for my reply; when I ask for a change, make it with the /tdd loop and take the review stop again.

A seam is done when I have approved its test list and its review stop, and all its tests are green. Start the next seam only then.
