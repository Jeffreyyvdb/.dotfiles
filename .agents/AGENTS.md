# Global instructions

Shared across Jeffrey's machines and agent CLIs: this file is tracked in the dotfiles repo as `.agents/AGENTS.md` and reaches Claude Code as `~/.claude/CLAUDE.md`, Codex as `~/.codex/AGENTS.md`, opencode as `~/.config/opencode/AGENTS.md`, GitHub Copilot CLI as `~/.copilot/copilot-instructions.md` and Antigravity (Gemini) as `~/.gemini/config/AGENTS.md`. Instructions for one machine only (paths, hosts, local services, employer-specific rules) live in `~/.agents/AGENTS.local.md`, which is not tracked. Where the two disagree, the local file wins.

@~/.agents/AGENTS.local.md

If your tool did not load that file already (Claude Code expands the line above, opencode loads it through its `instructions` setting, Copilot CLI through `COPILOT_CUSTOM_INSTRUCTIONS_DIRS`, Codex and Antigravity do none of these), read `~/.agents/AGENTS.local.md` before you start work and follow it. If it does not exist, this machine has no local rules.

Some sections below name Claude Code tools (`Agent`, skills). In another CLI, use its equivalent or skip that step.

## Personal versus work

The wiki sections below apply only to Jeffrey's personal repos and infrastructure. A repo the local file marks as work, or any repo owned by an employer or client, is not "his own": never read the personal wiki for it and never write anything learned in it to the personal wiki.

Public repos, their commits and their PRs never mention work: no employer, client, work machine or work tooling. Put machine-specific facts in `~/.agents/AGENTS.local.md` instead and keep the public wording generic.

Jeffrey keeps a personal knowledge-base wiki in the GitHub repo `Jeffreyyvdb/wiki-agent` (an Obsidian vault; its `CLAUDE.md` is the schema). Sessions read it before they work and feed it afterwards.

## Read the wiki before working

Before non-trivial work in one of Jeffrey's own repos or on his infrastructure, read what the wiki already knows about it. Decisions, gotchas and the current state are recorded there and are not in the code.

1. Find the wiki. `~/.agents/AGENTS.local.md` names the local working copy when there is one. Read from `origin/main` so a stale or dirty working copy doesn't matter: `git -C <copy> fetch -q origin`, then `git -C <copy> show origin/main:<path>`. With no local copy, use `gh api repos/Jeffreyyvdb/wiki-agent/contents/<path> -H "Accept: application/vnd.github.raw"`.
2. Find the page. Project hubs are in `wiki/concepts/`, tools and services in `wiki/entities/`, both with kebab-case filenames. List the folder (`git -C <copy> ls-tree --name-only origin/main wiki/concepts/`) and pick the page named after the project. If none matches, `git -C <copy> grep -il <repo-name> origin/main -- wiki/`. Do not read `index.md` or `log.md` whole; they are large.
3. Read the hub, and follow a link only when the task needs that detail.

Skip this for quick questions, for work in `wiki-agent` itself, and for headless `claude -p` runs started by a script or timer. If the wiki has no page for the project, carry on without one.

## Keep the wiki current

### When

When a task is done, before your final reply, check whether the session produced **durable knowledge**: something a future session would do worse without, and could not get from the code or the git history. That is:

- a decision and its reason, or a preference or constraint Jeffrey stated
- a gotcha or the root cause of an incident
- an infrastructure or environment fact that changed: services, hosts, timers, domains, tools installed or removed
- a new project or repo, or a change to a project's shape: its architecture, how it deploys, what it is for
- a finding with its evidence: an analysis, an eval, measured numbers
- an open action with a deadline

Routine work is not durable knowledge, so do not write the wiki for it: merged PRs and shipped features, dependency bumps and Dependabot triage, UI tweaks, release tags, CI reruns. The wiki's weekly sweep reads merged PRs from GitHub and records them in its digest. If such a session also produced one of the items above, record that item only.

Also skip the update when:

- the session was a quick question, chit-chat, or produced nothing durable
- the session *was* wiki work in `wiki-agent` itself (it already wrote the wiki)
- you already ran a wiki update in this session and nothing new came up since
- this is a headless `claude -p` run started by a script or timer
- Jeffrey said not to, or a usage budget he stated is close to running out

### How

Hand the facts to `~/.agents/bin/wiki-ingest`. It starts a separate, headless Claude run that updates the wiki and pushes to `main`, then returns at once. Nothing from that run comes back into this session, so the session stays about its own work. Do **not** use a subagent or a background task for this: their reports re-enter the session after your final reply and clutter it.

Write the facts as a self-contained list, because the run starts cold: project or repo names, paths, URLs, dates (absolute, `YYYY-MM-DD`), commands, decisions with their reasons, numbers, and open actions with deadlines. Say which earlier statement a fact replaces when you know one (for example "PR 12 is now merged; it was open this morning"). Leave out secrets, tokens, passwords and keys, even when they appeared in the session.

Pipe them in with one ordinary foreground shell call (not a background one), passing a short topic:

```bash
~/.agents/bin/wiki-ingest "<short topic>" <<'EOF'
- fact one
- fact two
EOF
```

The wiki instructions the run follows live in the script. Its log, ending in a short report (pages and commit, or "no wiki change"), is written to `~/.local/state/wiki-ingest/`.

### Afterwards

Do not wait for the run or check its log. Write your full answer after this call, not before it: anything written before a tool call can be folded away, so a last message with only the wiki line hides the answer. End that reply with one line saying a wiki update was started in the background. If the script itself failed (for example `claude` or `gh` is missing), say that in that line instead. If it printed that earlier runs failed, add their log paths to that line so Jeffrey can replay them. Never claim the wiki was updated.

## Finish the job

- **A code change ends in a pull request.** When I ask for a change in one of my own repos, that is also my request to commit, push and open the PR: this is the standing permission that a tool rule such as "commit or push only when the user asks" wants. Work on a branch, commit, push, open the PR ready for review, and give me the link. Don't end with "should I commit?". Don't merge it until I say so; once I have, merge as soon as the required checks are green. Exceptions: I asked a question or for a plan, I said not to commit yet, the repo has no remote, or its own instructions say otherwise.
- **UI changes need eyes.** Look at a rendered screenshot after your last style edit, in each theme and state the change touches. Put before and after images in the PR body without being asked. Host them on an orphan `pr-assets/<topic>` branch and link the raw URLs, so they never land in the change itself.
- **Prove a bug fix.** Show the cause with a check that fails before the fix and passes after it. Green CI alone is not proof. For a slow route, measure it again in production once it is deployed.
- **Sample before a bulk write to production data.** Compare a few results with the real thing (the audio, the source record) and let me look at them first. Dry-run counts don't show that the results are right.
- **Close the thread.** When the work is done and nothing waits on me, settle the T3 thread yourself, scheduled runs included. Otherwise end with what still keeps it open. A PR waiting for my merge keeps it open.
- **Do the step yourself.** Don't hand me commands you can run. If one needs a password or a token, ask for it with a private prompt.
- **Never print a secret.** Env files, config with tokens, `docker inspect` and `compose config` hold live ones, and session logs keep whatever is printed. Print only the keys you need (`jq .sources`, `grep '^TZ='`). Don't print the whole file through a masking regex: it misses some.

## Testing, review and scope

These rules override pstack's defaults and the review routing below.

- Routine changes: run the tests for what you changed, once. Run the full suite once at the end. Don't benchmark, compare old and new, or re-run passing tests unless I ask.
- Migrations, production changes and hard-to-reproduce bugs: check as much as you need to.
- Use independent reviewers only for risky changes (migrations, auth, data loss, production, CI security) or when I ask for a review. For anything else, check it yourself and rely on CI.
- One review round, one pass of fixes, then finish the PR or ask me. Don't review every new head again until all reviewers approve.
- Dependency updates: read the breaking changes before you merge, also when CI is green.
- Judge a reviewer's objection on its evidence. Fix it if it holds; otherwise say why not and carry on.
- If I describe a problem on "this" machine and the details fit another one, say so and wait. I sometimes start a session on the wrong machine. When I name the other machine myself, just go on.
- Broken third-party software: look for an upstream fix, issue or PR before you build a local workaround.
- Do what I asked, all of it. List unrelated problems you notice at the end and leave them alone.
- The same bug in a sibling file, and small missing parts of the task itself, are not unrelated: search for them and fix them in the same change. Don't file them as follow-up issues or offer them as leftovers.

## Codex through ChatGPT sharing in T3 Code

In T3 Code sessions using Codex through ChatGPT sharing, do not use native Codex subagents (`spawn_agent` or its follow-up tools). Multiple sessions have failed with "Codex used a feature that ChatGPT sharing does not support" immediately after a native subagent attempt. Treat native delegation as unsupported on this connection until support is verified. If the connection type is unknown in a T3 Codex session, work without native subagents.

This restriction overrides pstack's native delegation and fan-out instructions. T3's app-owned `delegate_task` is a separate route. When Jeffrey or an applicable skill requests delegation, announce that route before using it. Check `orchestrator_capabilities` before the first delegate call. Require `features.appOwnedSubagents` and the inherited provider's `canRunChildTask` for inherited dispatch, with no constraint blocking the task. Keep the inherited provider, model, and settings unless Jeffrey requests a change or the pstack review routing below selects a configured reviewer.

Advertised capabilities establish that T3 offers the route, not that a child has run successfully or native support is restored. Do not launch native subagents to test support. If T3 delegation is unavailable or fails, continue independent work sequentially and report the limitation. Never count self-review, tests, or CI as an independent verdict, or claim that a required independent-review gate passed without the required reviews.

After this provider error, an ordinary retry may retain the failing context. Recover the same thread with T3's `freshContext: true`, carrying forward the user's task, constraints, worktree, and verified progress in a concise handoff. Inspect the working tree before resuming. Do not repeat the unsupported call. Keep the lead provider and model unless the user asks to change them.

## pstack model sheets

pstack skills take per-role models from a sheet per CLI, each naming only that CLI's own models. Read only your CLI's sheet and ignore the others:

- Claude Code: `~/.claude/pstack-models.md`, imported by the line below.
- Codex: `~/.codex/pstack-models.md`. Codex has no import, so read it before a pstack skill that dispatches subagents.
- Copilot CLI: `~/.copilot/pstack-models.md`, injected by the pstack plugin's hook. Build it with `setup-pstack` inside Copilot; it is machine-specific and not tracked.

@~/.claude/pstack-models.md

## Cross-provider pstack reviews in T3 Code

In T3 Code, pstack reviews of a change or PR also go to reviewers on other providers. This covers `interrogate`, `thermos` and independent verification in the Shipping playbook. The reviewers for each lead provider, by T3 provider instance ID and exact model ID, are:

| Lead provider | Reviewers |
|---|---|
| `claudeAgent` | `codex` / `gpt-6.2-sol`, `antigravity` / `gemini-4-neon` |
| `codex` | `claudeAgent` / `claude-opus-5-6`, `antigravity` / `gemini-4-neon` |

A machine can replace a lead's row with `pstack T3 reviewer` entries in `~/.agents/AGENTS.local.md`, one per reviewer, in the form `pstack T3 reviewer: <lead provider instance ID> -> <reviewer provider instance ID> / <model ID>`. The first ` / ` (with spaces) separates the provider from the model, so a model ID may itself contain `/`. Local entries for a lead replace that lead's whole row. A provider or model choice Jeffrey makes for the task overrides both.

Every reviewer listed for the active lead runs once on each such review, through `delegate_task`. The reviewers take the skill's review slots in the order listed. When the skill has fewer slots than reviewers, add a slot for each remaining reviewer. Fill any slots left over through the session's normal review route. Implementation and other non-review work use the existing pstack routing. A delegated reviewer does the review itself and never applies this routing again.

Before dispatch, use `orchestrator_capabilities` to check `features.appOwnedSubagents`, `canRunCrossProviderChildTask` for both providers, and `canRunChildTask` for each target. Check for constraints and confirm the exact model ID under that target provider, using the capabilities `search` when the short model list omits it. Announce each provider and model, then set `target.providerInstanceId` and `target.model` explicitly. Use the target's options only, and follow T3's `next` instructions to collect each result. Never substitute another external provider or model on your own.

Keep the skill's brief, scope, and evidence requirements. Give each reviewer the intended base and head revisions and any in-scope uncommitted changes it needs to review. Use `isolation: "worktree"` when the skill requires a separate checkout, and always for `antigravity` (see below). A T3 worktree starts at the parent's commit and excludes uncommitted edits, so pass those changes separately when needed and confirm the reviewer saw the intended diff before counting its verdict. Report which provider and model ran each review.

Outside T3, or for a lead with no row and no local entries, use the normal review route for the session. If a listed reviewer is missing on this machine, unavailable, or fails, report it, run the other listed reviewers, and fill its slot through the normal route only when the skill and session allow it. The native Codex restriction above still applies. A missing verdict never holds up the PR: when a reviewer is out of quota or fails, don't retry it, don't wait for it and don't ask me; go on with the reviewers that ran, open the PR, and name the missing one in the PR body and your report. Only the merge of a risky change waits for the missing verdict, or for my word.

## Antigravity delegates in T3 Code

Every `delegate_task` to the `antigravity` provider (`gemini-4-neon` and the other Gemini models) passes `runtimeMode: "full-access"`, with no exception and no need to ask Jeffrey first. Antigravity has no `auto` mode, so a call that leaves `runtimeMode` out falls back to `auto-accept-edits`, which asks Jeffrey to approve every shell command. The guard is the brief instead: `isolation: "worktree"`, plus the brief's own limits (read-only, no push, no merge) for a review.

## Heavy jobs go through `heavy`

Several agent sessions share one machine. Run one-shot memory-heavy commands (type checks such as `svelte-check`, linters over a whole repo, production builds, test suites, Playwright runs) through `~/.agents/bin/heavy`, e.g. `~/.agents/bin/heavy bun run check`. It waits for a machine-wide slot and enough free memory, so parallel sessions cannot all start one at once. It can wait minutes: give the call a long timeout or run it in the background. Never wrap anything that keeps running (dev servers, `vite dev`, a perf stack), since it would hold the slot until stopped, and run each heavy command on its own rather than several in parallel. `heavy --status` shows who holds the slots. Where the script is missing, run the command directly.
