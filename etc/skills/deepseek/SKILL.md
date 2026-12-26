---
name: deepseek
description: How to hand coding work to DeepSeek through opencode while you plan, write briefs, review and land the result. Use this whenever the user asks to orchestrate, delegate to, or code with DeepSeek or opencode, or wants a cheaper model to write the code while you supervise.
---

# Orchestrating DeepSeek in opencode

You plan, write briefs, review and commit. DeepSeek writes the code. It is fast,
cheap and good at a well-described change. It is weak at judging whether a change
is worth its size, so design and review stay with you.

Do small edits, tricky debugging and anything that needs a design decision
yourself. Writing a brief for a ten-line change costs more than the change.

## Setup

Give DeepSeek its own worktree, outside the repository, so that it can't disturb
the user's checkout:

```console
git worktree add --detach "$SCRATCH/deepseek" HEAD
```

It keeps its own build directory there. Reuse the worktree between tasks, and
remove it when you are done with `git worktree remove --force`.

The model is `opencode-go/deepseek-v4.1-flash`, which the user pays for through
OpenCode Go. Other providers may be signed in too. Don't switch to one without
asking, since it bills somewhere else. If a run fails because of a key, a quota or
a payment, stop and tell the user.

## Run

`scripts/deepseek` is next to this file:

```console
scripts/deepseek run <worktree> <brief> <log> [session]
scripts/deepseek report <log>
```

`run` blocks until DeepSeek is done, often for 5 to 30 minutes, so start it in the
background. It then prints the last tool calls, any errors and the final message.
`report` prints the same for a run that is still going. Pass the session from the
report to continue with a follow-up brief, which is cheaper than starting over when
the context still matters.

The script clears the environment, so that secrets in it don't reach the model.
Keep it that way, and don't add `--auto`, which would approve every permission.

Run one task at a time in a worktree. Two builds at once also use a lot of memory.

## Brief

DeepSeek sees nothing of your conversation. Write each brief to a file that stands
on its own:

1. **Task**: one change, in a sentence or two, with an example of the result.
2. **Design**: the types, files and functions to add or change, by name, and what
   each is responsible for. Decide this yourself. Name the existing code to read
   first.
3. **Edge cases**: what must not happen, and what to do when unsure. For example,
   "a wrong warning is worse than a missing one".
4. **Tests**: which cases to cover, and where. Ask for the fewest that cover the
   change.
5. **Out of bounds**: files it must leave alone, such as docs and the changelog.
6. **Style**: the user's rules, copied in. DeepSeek may not have your
   instructions, and it won't infer the rules from the code reliably.
7. **Rules**: the block below.
8. **Done when**: the exact format, lint and test commands that must pass, and a
   request for a short report of what changed, what differs from the brief and why,
   and the result of each command.

```markdown
## Rules

- Work only inside the current directory. Don't read files outside it, except the
  sources of dependencies.
- Don't print environment variables.
- Don't commit, stage, push, switch branches or use the network.
- Don't add dependencies. Don't weaken, delete or skip tests.
```

Split a large change into steps that each leave the tests passing, and land one
before starting the next. If tests can't pass in its sandbox, for example because
they need a terminal, name them, or it will spend the whole run on them.

## Review

Treat the report as a claim, and read the whole diff:

```console
git -C "$WORKTREE" add -A && git -C "$WORKTREE" diff --cached
```

Look for what it tends to get wrong:

- **Too much code.** A flag threaded through twenty places, or a hand-written
  version of something that exists. Ask what the smallest version would be. If the
  design is wrong, throw that part away and write it yourself.
- **Too many tests**, or tests that repeat what the code does.
- **Scope**: unrelated edits, changed expectations, loosened checks, new comments.
- **Edge cases from the brief** that were quietly skipped.

Fix small things yourself in the worktree. Send bigger ones back as a follow-up
brief in the same session. After two failed attempts at the same problem, do it
yourself.

## Land

Move the change to the real checkout as a patch, and run every check again there:

```console
git -C "$WORKTREE" add -A
git -C "$WORKTREE" diff --cached --binary HEAD > "$SCRATCH/change.patch"
git apply --index "$SCRATCH/change.patch"
```

`add -A` matters: without it, the patch misses new and deleted files. Commit and
push only if the user wants that, under their usual rules. Then bring the worktree
up to date for the next task, keeping its build directory:

```console
git -C "$WORKTREE" reset --hard
git -C "$WORKTREE" clean -fd
git -C "$WORKTREE" checkout --detach "$(git rev-parse HEAD)"
```

When you report to the user, say what DeepSeek wrote, what you changed, and which
checks you ran yourself.
