# pstack

A port of [pstack](https://github.com/cursor/plugins/tree/main/pstack) by [poteto](https://github.com/poteto) (Lauren Tan) for any agent that supports the Agent Skills format, such as Claude Code, Codex, OMP, and the other agents the [Skills CLI](https://www.skills.sh/docs/cli) supports.

Upstream pstack is a Cursor plugin for rigorous agent engineering: planning, verification, review panels, PR babysitting, and overnight runs. This repo carries its skills as one host-neutral catalog in `.agents/skills/`. It is a port, not a rewrite. The skills are poteto's.

## Install

Install every skill for every agent the CLI detects:

```bash
npx skills add yashptel/pstack --all
```

This writes to the current project. To install for every project, add `--global`:

```bash
npx skills add yashptel/pstack --all --global
```

Use `--agent` to pick one agent and `--skill` to install only the skills you need. To pin a release, add its tag, for example `yashptel/pstack#0.15.2-port.2`.

To update installed skills, run `npx skills update`. To remove them, run `npx skills remove`.

Each agent names the skills its own way. Codex invokes `poteto-mode` as `$poteto-mode`, Claude Code as `/poteto-mode`, and OMP lists it as `skill:poteto-mode`.

## Get started

1. Run `setup-pstack` and choose a model for each role, or choose `inherit-parent` or `auto` to use the current chat model. It writes your choices to your agent's model configuration. Skip it and each role uses the current chat model.
2. Use `poteto-mode` whenever the work needs rigor. It reads your request, picks a playbook, and runs the other skills as the steps need them.

The [guide](./docs/guide/README.md) walks a first real task end to end.

## How the port differs from upstream

The catalog is host-neutral. Skills say "the host's subagent mechanism" where upstream names a Cursor tool, and they carry no invocation sigils, host paths, or host tool names.

The catalog is model-neutral. Upstream sets a default model for each role. Here a role uses the model `setup-pstack` configured, or the current chat model when none is configured, so a new model release never leaves you on an old default.

Upstream review panels mix model vendors. A single agent often has one vendor, so where upstream says "a different model family", this port says "a different model". A finding two models from one vendor both raise is weaker evidence than upstream's cross-vendor agreement.

The `comment-sicko` reviewer that `no-comments` runs ships as a brief in `no-comments/references/`, since the Skills CLI installs skills, not subagent definitions.

These parts of upstream are not ported:

- `automations/benny/`, upstream's Slack triage and repro pack.
- `make-bot-ui`, which depends on Cursor-only routines, webhooks, and UI tooling.
- The Cursor-specific multi-phase plan checker.
- The `poteto-agent` subagent definition. Skills spawn the host's own subagents.
- The `statechart` skill's test corpus, which would quadruple the install size. The skill and its CLI ship.

## Layout

```
.agents/skills/   the skill catalog that npx skills installs
docs/guide/       the guide
scripts/          maintainer checks and the upstream sync
```

## Versioning and syncing

A release tag tracks upstream with a port suffix. `0.15.2-port.2` is upstream `0.15.2` plus port revision 2. [`.sync-baseline.json`](./.sync-baseline.json) records the upstream commit this port was last reconciled against.

The `Upstream sync` workflow runs every Monday. It opens a PR with a checklist of upstream changes since the baseline. `scripts/sync-upstream.sh` writes the same report locally without opening a PR.

To do a sync, run `scripts/sync-upstream.sh --apply`. It merges each upstream change into the working tree, lists the files left with conflict markers, and records the new baseline. Resolve the conflicts with the rules in [PORTING.md](./PORTING.md), run the checks below, and commit the result with `.sync-baseline.json`.

Run the maintainer checks with these commands:

```bash
scripts/verify-portable.sh
scripts/verify-skills-cli.sh
scripts/sync-upstream.test.sh
```

## License

MIT. Copyright remains with Lauren Tan for the original work. The port adds its own line. See [LICENSE](./LICENSE).
