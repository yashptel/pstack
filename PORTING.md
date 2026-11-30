# Porting upstream changes

This repo ports [pstack](https://github.com/cursor/plugins/tree/main/pstack) to one host-neutral Agent Skills catalog in `.agents/skills/`. Upstream is the source of truth. A ported file is the upstream file with only the changes this page requires.

## Sync procedure

1. Run `scripts/sync-upstream.sh --apply`. It merges every upstream change since `.sync-baseline.json` into the working tree and lists the files left with conflict markers.
2. Resolve each conflict to the upstream side, then apply the rules below. Do the same for every added file and every merged file.
3. Run the checks in the README. `scripts/verify-portable.sh` must pass.
4. Commit the result with `.sync-baseline.json` in one PR.

## Keep upstream's text

- Start from upstream: `git show upstream/main:pstack/<path>`.
- Change a sentence only when a rule below requires it. Keep upstream's wording, order, and punctuation everywhere else.
- Drop local text that upstream never had (check `git show <baseline>:pstack/<path>`), unless it states a portability fact, such as "workers run locally".
- When upstream deletes or merges a file, follow upstream.

## Make it host-neutral

| Upstream | Port |
|---|---|
| A slash command for a pstack skill, such as `/how` or "Use for /arena," | "the **how** skill". In a description, drop the slash command. |
| `Task`, `subagent_type: generalPurpose`, `poteto-agent` | a subagent, through the host's native subagent mechanism |
| `readonly: true` | a read-only subagent |
| `run_in_background: true` | in the background, when the host supports it |
| `environment: "cloud"`, Cursor cloud agents | a separate worker environment when the host offers one. Otherwise workers run locally in their own worktree, and N stays small. |
| `cloud_base_branch` | the host's native base-branch option, or tell the worker to check out the branch first |
| `resume` | reuse the subagent when the host can resume it, otherwise spawn a fresh subagent and paste the earlier result into its brief |
| `file_attachments` | list the paths in the brief |
| `AskQuestion` | ask the user with the host's native question mechanism |
| `Read`, `Grep`, `Glob`, `Bash` as tool names | plain verbs: read, search, run |
| `~/.cursor/rules/pstack-models.mdc` | the pstack model configuration that the **setup-pstack** skill writes |
| `.cursor/skills/` | `.agents/skills/` |
| `.cursor/worktrees/` | `.worktrees/` |
| `.cursor/rules/*.mdc`, always-applied rules | the agent instruction file, such as `AGENTS.md` |
| `~/.cursor/projects/<slug>/agent-transcripts/` | the host's transcript store for this workspace. When the host files sessions by date, filter by workspace metadata. |
| `~/.cursor/plugins/` | wherever the host installed the skill |
| `/loop`, `/goal`, Cursor Automations, routines, webhooks | the host's scheduled or recurring wake, when it has one |
| `cursor-team-kit` skills: `/deslop`, `control-ui`, `control-cli` | the inline instructions in the **poteto-mode** skill: a slop pass, and verification on the real surface with a repeatable harness |
| Cursor's built-in `create-skill` | the Authoring or modifying a skill playbook in the **poteto-mode** skill, which uses the host's skill-authoring workflow when it has one |
| A link out of the catalog, such as `../../README.md` or `../../docs/guide/` | `https://github.com/yashptel/pstack/blob/main/<path>` |

A step that needs a feature the host lacks becomes one line in the reply, `Skipped: <step>. <reason>.`, and the run continues.

## Make it model-neutral

- Write no model identifier: no `claude-*`, `gpt-*`, `grok-*`, `gemini-*`, `fable`, `opus`, `sonnet`, or `haiku`.
- A default model becomes "the configured `<role>` model, otherwise the current host's model".
- A panel of named models becomes "the configured `<role>` list. Without one, run each seat on the current host's model."
- "A different model family" or "another vendor" becomes "a different model".
- Reasoning effort stays as a level (low, medium, high). Map it to the host's effort setting when the host has one.

## Not ported

- `automations/benny/`
- `skills/make-bot-ui/`
- `skills/statechart/scripts/test/`, which would quadruple the install size
- `agents/poteto-agent.md`. Skills spawn the host's own subagents.
- `plugin.json`, `.cursor-plugin/`, `docs/harness/`, and upstream's `README.md`

`agents/comment-sicko.md` maps to `.agents/skills/no-comments/references/comment-sicko.md`. `scripts/sync-upstream.sh` holds this mapping in `destinations()`.
