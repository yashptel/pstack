---
name: setup-pstack
description: Configure which models pstack uses per role and at what reasoning budget. Detects your available models and writes an always-applied rule that overrides the skill defaults. Use for "configure pstack models", "pstack budget", or changing pstack's model choices.
---

# Setup pstack

Use the host's native model-configuration mechanism to write the pstack model configuration, an always-applied rule that sets pstack's model per role. Without a line for a role, that role runs on the current host's model.

## Steps

### 1. Detect available models

Enumerate the model identifiers you can pass to a subagent in this session. That is the dependable source. If the host also exposes a models API or CLI that lists the user's entitled models, prefer it for completeness. If you cannot detect any, ask the user to paste the identifiers they have access to. Never write a real identifier you have not confirmed is available. The aliases `inherit-parent` and `auto` are always valid even though they are not detected identifiers.

### 2. Load current state

Every role defaults to the current host's model. If the pstack model configuration already exists, read it and treat its `# budget` line and its role values as the current choices. Otherwise start from those defaults. A line whose role is not in step 5, such as `hardest tasks`, `architect runners`, `reflect tooling`, or `why investigators`, is from a retired role. Drop it.

A configuration without the `# defaults: 3` line comes from an older setup. A `# budget: unlimited` line in it becomes `large`, because no role runs above `xhigh`. Every other value is the user's choice and stays, including every `inherit-parent` or `auto` value. Tell the user which values you replaced.

### 3. Budget, map, and confirm

**(a) Ask for a budget.** Ask the user with the host's native question mechanism in preference to free text. Offer these three options with these exact labels, and name the current budget when the configuration records one. With no configuration, say that `large` matches the skill defaults.

- `large — xhigh reasoning`
- `medium — high reasoning`
- `small — medium reasoning`

**(b) Apply it.** Build the working table from the skill defaults, and on a re-run keep any role you changed by family, list, or alias (`inherit-parent`, `auto`). Families are the ones Phase A of the **arena** skill defines. Each role has a target effort, which is its default's effort moved by the budget. The defaults are `xhigh` for `feature, refactoring`, `bug-fix`, `perf-issue`, `hillclimb`, and `judgment and prose`, and `high` for `swarm workers` and every panel entry. `large` keeps it, `medium` lowers it one step, and `small` lowers it two steps, on the ladder `xhigh` > `high` > `medium` > `low`. No role runs above `xhigh`, and a target at the bottom of the ladder stays there. Most defaults are at `xhigh`, and each budget label names where those land. Set the effort of every real model in the role, panel entries included, to the role's target, through the identifier's effort token or the host's effort setting. If the result is not a detected model, use the same family's detected model with the highest effort at or below the target, else mark the role as needing a choice. `inherit-parent` and `auto` do not change.

**(c) Show the roles and confirm.** Show every role with its model, marking any real identifier not in the detected set as needing a choice. Also list each line step 2 dropped. Ask whether to accept as-is or change specific roles, offering the detected models at `xhigh` or below plus `inherit-parent` and `auto` (both mean: this role runs on the parent chat model) as the options. Ask the user with the host's native question mechanism in preference to free text. For panel roles (arena runners, interrogate reviewers) the value is a list, and one subagent runs per entry, alias entries included, so the list length sets the count. `arena cross-judge pool` is also a list, but Arena runs one judge. It tries only values on a different model from the parent's, in list order, so order it by preference. An `inherit-parent` or `auto` value never judges. `swarm workers` is the default model for every worker unless a race or comparison assigns another model per arm.

### 4. Validate

Every real identifier written must be in the detected set and at `xhigh` or below. `inherit-parent` and `auto` always pass. If a chosen real identifier is not available, stop and ask again.

### 5. Write the rule

Apply the configuration through the host's native mechanism, and use one line per role when it supports a text-based rule. Write the `# defaults: 3` line, a `# budget` line with the chosen label and the effort that label names, and one line per role, using the same labels poteto-mode uses. Overwrite the whole rule so re-runs stay idempotent. Shape:

```
---
description: pstack per-role model choices (overrides skill defaults)
alwaysApply: true
---
# pstack model configuration. One line per role. Delete a line to fall back to the skill default.
# `inherit-parent` or `auto` as a value: the role runs on the parent chat model (pass no model to the subagent). Alias entries in a panel list still count toward its fan-out.
# defaults: 3
# budget: large (xhigh)
feature, refactoring: <configured model>
bug-fix: <configured model>
perf-issue: <configured model>
hillclimb: <configured model>
judgment and prose: <configured model>
arena runners: <configured model>, <configured model>, <configured model>
arena cross-judge pool: <configured model>, <configured model>
swarm workers: <configured model>
interrogate reviewers: <configured model>, <configured model>, <configured model>
```

### 6. Confirm

Tell the user the rule was written and that it applies to new sessions. Re-running this skill updates it.

### 7. Offer a verification skill (optional)

Check whether the project has a way to drive the real app for proof (a `verify-*` skill, or an existing harness). If not, offer once: "want a project-local verification skill, so agents can drive the app the way a user does and prove changes work? I can generate one with the **create-verification-skill** skill." On yes, invoke that skill through the host's native skill mechanism. On no, move on without pushing.

### 8. Offer a formal verification skill (optional)

Check whether the project already has a formal verification skill (a project skill that runs a model checker, a proof, or another verifier against the code). If not, offer once: "want a formal verification skill, so agents can prove a key property of your code holds in every case in scope, not only the cases tests reach? I can generate one with the **create-formal-verification-skill** skill." On yes, invoke that skill through the host's native skill mechanism. On no, move on without pushing.
