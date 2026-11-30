---
name: poteto-help
description: Guides users through pstack setup, poteto-mode, and picking the skill, playbook, or principle for a task.
disable-model-invocation: true
---

# Poteto help

Answer the user's question about pstack, hand them a prompt they can send, and link the file the answer came from. For a help question, don't start the work. The user asked how, and a pstack run spends real tokens, so let them send the prompt.

A message that asks for work, such as "use pstack to fix this bug", is not a help question. Read [`poteto-mode`](../poteto-mode/SKILL.md) and do the work under it.

This file maps questions to the skills and guide pages that hold the answers. Those files own the details. Read the file you route to before you quote it, and trust it when it disagrees with this map. The links here point into the installed skills, which the user may not be able to open, so give the user the file's public copy: `https://github.com/yashptel/pstack/blob/main/.agents/skills/` followed by its path.

## Find out what they need

Infer the need from the message and the conversation. A named situation, such as "which skill reviews a PR?", goes straight to its section. If the need is still unclear, ask one multiple-choice question with these options, then answer only the section they pick:

- Get set up
- Start a task with the **poteto-mode** skill
- Pick a skill for a situation
- Fix a run that went wrong
- Make pstack my own

Check the state that changes the answer, and mention it only when it does:

- No pstack model configuration from the **setup-pstack** skill means it hasn't run for this user, so every role uses the current host's model.
- No `verify-*` skill or other app harness in the project means agents have no scripted way to drive the app. Mention the **create-verification-skill** skill when the question is about proving a change works.
- No formal verification skill in the project means no property is checked past what tests reach. Mention the **create-formal-verification-skill** skill when the question is about a race, an invariant, or another case tests rarely hit. When one exists and the code it covers changed after the commit it records as last in sync, mention the **maintain-formal-verification-skill** skill if the question touches that code.

When the model configuration is missing and it matters, ask whether the user wants to pick a model for each role and a reasoning budget now. It matters when the user is new, the question is about setup or cost, or the answer depends on which models run. Ask at most once per chat. If the need is also unclear, ask both questions together. Offer two choices:

- Now: tell them to invoke the **setup-pstack** skill, and answer their question too.
- Later: answer their question, and add one line saying every role runs on the current host's model until they run the **setup-pstack** skill.

## Get set up

1. Install with `npx skills add yashptel/pstack --all`. Add `--global` to install for every project.
2. Run the [**setup-pstack**](../setup-pstack/SKILL.md) skill. It asks for a reasoning budget, maps a model to each role, and writes the pstack model configuration. The configuration applies to new chats. Then it offers once each to generate a verification skill and a formal verification skill for the project, unless the project already has one.
3. Start a real task with the **poteto-mode** skill, a goal, and a check that can pass or fail.

Installing changes nothing until the user invokes a skill. Only the **setup-pstack** skill loads from the user's words. Each host invokes a skill its own way, so give the skill's name and let the user type it in their host's form. The [README](https://github.com/yashptel/pstack/blob/main/README.md) and [guide page 1](https://github.com/yashptel/pstack/blob/main/docs/guide/01-setup.md) have the details. Offer to word their first prompt with them, per [`references/prompting.md`](references/prompting.md).

If cost is the worry, say where the tokens go and how to spend fewer. pstack spends extra tokens on subagents and review panels. Rerun the **setup-pstack** skill and pick a smaller budget or cheaper models. A role set to `auto` or `inherit-parent` runs on the chat's model, which saves tokens when the chat runs on a cheaper model. A shorter panel list runs fewer subagents, one for each entry. Save the **poteto-mode** skill for work that needs rigor.

A step that needs a feature the host lacks is skipped with a one-line note, and the run continues.

## Start a task with the **poteto-mode** skill

The **poteto-mode** skill matches the task to a playbook, copies the playbook's steps into the todo list, and runs the other skills as the steps need them. A good prompt states the goal and how to tell it's done. It doesn't list skills, because a hand-written sequence tends to drop or reorder steps the playbook would keep. Read [`references/prompting.md`](references/prompting.md) before you help word one. [Guide page 2](https://github.com/yashptel/pstack/blob/main/docs/guide/02-poteto-mode.md) has examples.

Invoking the **poteto-mode** skill attaches it to one message. It fades as the chat moves on, so start each new task with it. Mid-chat, "new task" makes the mode match a fresh playbook.

## Pick a skill

The default answer is the **poteto-mode** skill, which runs most of the others when its steps need them. Name a skill directly when the user wants more or less of something than the playbook gives. Read the skill before you recommend it, and give one example prompt.

| The user wants to | Skill |
|---|---|
| Do any non-trivial task with rigor | [**poteto-mode**](../poteto-mode/SKILL.md) |
| Check that the agent understood their goal and the problem before it starts | [**in-your-own-words**](../in-your-own-words/SKILL.md) |
| Get a prompt rewritten deeper, not bigger, before sending it: what a top professional would add, their raw material and methods, and an outside check. It returns the prompt and doesn't do the task | [**sharpen**](../sharpen/SKILL.md) |
| Learn the expert words for what they're building, including words borrowed from neighboring fields, with every cited source checked, and get their description rewritten with them | [**reframe**](../reframe/SKILL.md) |
| Know how code works now, or where new code should live | [**how**](../how/SKILL.md) |
| Know why code is shaped this way, or where a number came from | [**why**](../why/SKILL.md) |
| Understand a change or subsystem, explained plainly | [**teach**](../teach/SKILL.md) |
| Catch up on their own recent work on a topic | [**recall**](../recall/SKILL.md) |
| Catch up on what changed in this chat since their last message, in plain words and small visuals, with every item waiting on them listed and decidable from the reply alone | [**ketchup**](../ketchup/SKILL.md) |
| Catch up like the **ketchup** skill, in a short subtitled video of slides, with the waiting calls as text under it | [**ketchup-video**](../ketchup-video/SKILL.md) |
| Know what a small diff could break outside itself | [**blast-radius**](../blast-radius/SKILL.md) |
| Settle types and module shape before code that crosses a function boundary | [**architect**](../architect/SKILL.md) |
| Get several attempts at one brief, merged into the best one | [**arena**](../arena/SKILL.md) |
| Run parallel checks over slices, or race workers, each in its own worktree or a separate worker environment when the host offers one | [**swarm**](../swarm/SKILL.md) |
| Have different models review a diff and try to break it | [**interrogate**](../interrogate/SKILL.md) |
| Fix a bug test-first when a cheap local test exists | [**tdd**](../tdd/SKILL.md) |
| Apply TypeScript rules to `.ts` or `.tsx` work | [**typescript-best-practices**](../typescript-best-practices/SKILL.md) |
| Strip comments before review, using a reviewer that didn't write them | [**no-comments**](../no-comments/SKILL.md) |
| Clean AI tells out of prose | [**unslop**](../unslop/SKILL.md) |
| Write docs, an RFC, a README, a PR description, or a commit message to a standard | [**technical-writing**](../technical-writing/SKILL.md) |
| Hear the last reply again in plain words | [**bro**](../bro/SKILL.md) |
| Give agents a scripted way to drive the app and prove behavior | [**create-verification-skill**](../create-verification-skill/SKILL.md) |
| Bring a verification skill and its feature map back in line with the app | [**maintain-verification-skill**](../maintain-verification-skill/SKILL.md) |
| Formally verify a race, invariant, or other property that tests rarely reach | [**create-formal-verification-skill**](../create-formal-verification-skill/SKILL.md) |
| Bring a formal verification back in line after the code it covers changed, and learn whether a failure is drift or a bug | [**maintain-formal-verification-skill**](../maintain-formal-verification-skill/SKILL.md) |
| Show a TLA+ model or a Lean 4 proof as Mermaid charts, with the shortest path to each rule break or unproven gap | [**statechart**](../statechart/SKILL.md) |
| Vet a performance number before reporting or acting on it | [**benchmark-checklist**](../benchmark-checklist/SKILL.md) |
| Run a large or cross-cutting change, or one to review after stepping away | [**figure-it-out**](../figure-it-out/SKILL.md) |
| Keep a decision log during a run, and review it afterward | [**show-me-your-work**](../show-me-your-work/SKILL.md) |
| Pick a model for each role and a reasoning budget | [**setup-pstack**](../setup-pstack/SKILL.md) |
| Turn their own working habits into a personal mode skill | [**automate-me**](../automate-me/SKILL.md) |
| Turn what a finished task taught into skill edits | [**reflect**](../reflect/SKILL.md) |
| Stop agents from repeating the same mistakes in this repo | [**correct**](../correct/SKILL.md) |
| Find their way around pstack | **poteto-help** |

If a skill directory next to this one is missing from the table, read its frontmatter and route by its description. The `principle-*` directories are covered under principles below.

Close calls:

- The **how** skill explains what the code does. The **why** skill explains the reasons. The **teach** skill runs one or both and explains the result plainly.
- The **arena** skill gives every worker the same brief and merges the best parts. The **swarm** skill splits work into slices or a race and returns one report.
- The **interrogate** skill reviews the diff. The **blast-radius** skill looks for breakage outside the diff and proves the one fact that makes the change safe.
- The **recall** skill rebuilds context across recent chats. The **ketchup** skill covers only this chat since the user's last message. Resuming one specific chat or branch is the Session pickup playbook.
- The **figure-it-out** skill designs one rigorous run. The Autonomous run playbook drives one task to a finish condition.

Not in pstack:

- A slop pass and verification on the real surface with a repeatable harness are inline instructions in the **poteto-mode** skill.
- Scheduled or recurring runs use the host's scheduled or recurring wake, when it has one.
- pstack has no orchestrate skill. If the host lists one, another source provides it.

## Playbooks and principles

Playbooks are step lists inside the **poteto-mode** skill, not skills, so they can't be invoked on their own. Inside the **poteto-mode** skill, describing the task picks one, and these phrases name one directly:

- "babysit this pr" or "check on pr 123" runs Babysit. It drives the PR to merge-ready and stops there. It doesn't merge unless the user asks to merge, land, or ship.
- "land the stack" runs Shipping.
- "take over this branch" runs Session pickup.
- "pause safely" runs Pause safely.
- "full autopilot on this queue" runs Autopilot-full. "autopilot, don't merge" runs Autopilot-stack.
- "run the eval playbook" runs Eval.

Without the **poteto-mode** skill, a phrase such as "babysit this pr" can start another skill on the host for the same job instead. The Playbooks section of [`poteto-mode`](../poteto-mode/SKILL.md) lists every playbook. [Guide page 6](https://github.com/yashptel/pstack/blob/main/docs/guide/06-verify-and-ship.md) covers opening, babysitting, and landing a PR.

pstack has no planning skill. For work that spans phases or stacked PRs, asking the **poteto-mode** skill for a plan runs the [Multi-phase plan playbook](../poteto-mode/playbooks/multi-phase-plan.md), which writes the plan and doesn't implement it. For a design question, the Prototype playbook or the **architect** skill settles it in code first.

Principles are one-rule skills that the **poteto-mode** skill reads and cites in its replies. The user rarely invokes one. They steer with the names instead, as in "apply prove it works. show me the real output." Invoking a `principle-<name>` skill still loads one on demand. [Guide page 8](https://github.com/yashptel/pstack/blob/main/docs/guide/08-principles.md) lists them.

## Fix a run that went wrong

| Symptom | Fix |
|---|---|
| The mode stopped applying after a few turns | The skill fades as the chat moves on. Invoke the **poteto-mode** skill again at the start of each task. |
| A question got treated as the next step of the last task | Say "new task", or say the turn doesn't need the mode. |
| A new model choice had no effect | The configuration from the **setup-pstack** skill applies to new chats. Start one. |
| Runs cost more than expected | See the cost paragraph under Get set up. |
| A skill didn't load on its own | Only the **setup-pstack** skill loads from the user's words. The others load when the user invokes them or when the **poteto-mode** skill runs them, and it doesn't run every skill. |
| Parallel agents overwrote each other | Give each agent its own worktree, or a separate worker environment when the host offers one. |
| An overnight run moved but finished nothing | The host's scheduled or recurring wake needs a check that can pass or fail, not a duration. See [guide page 7](https://github.com/yashptel/pstack/blob/main/docs/guide/07-overnight.md). |
| The reply claims success from a green build | Ask for the real command, flow, stored value, or profile. That's the prove-it-works principle. |

For a run that drifts, [`references/prompting.md`](references/prompting.md) has one-line steers. [Guide page 10](https://github.com/yashptel/pstack/blob/main/docs/guide/10-recipes-and-pitfalls.md) has more pitfalls and the recipes worth copying.

## Make pstack my own

- The [**automate-me**](../automate-me/SKILL.md) skill drafts a personal mode skill from the user's own history, to use alongside the **poteto-mode** skill.
- The [**reflect**](../reflect/SKILL.md) skill, after a session, turns its lessons into skill edits the user approves.
- Asking the **poteto-mode** skill to write a skill for a workflow runs the authoring playbook. The eval playbook tests a skill change blind.
- Fix a misbehaving skill in its own PR, not inside the feature work where it went wrong.

[Guide page 9](https://github.com/yashptel/pstack/blob/main/docs/guide/09-make-it-yours.md) covers each of these.

## Reply

Lead with the answer. Give at most one example prompt in a code block, adapted from [`references/recipes.md`](references/recipes.md) when one fits, then the link to that file. Keep it short unless the user asked for the whole map.
