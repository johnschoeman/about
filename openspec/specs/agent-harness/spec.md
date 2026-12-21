# agent-harness Specification

## Purpose

Rules that constrain autonomous agents working in this repo: how they push, open pull requests, handle credentials and leave `main` protected.

## Requirements

### Requirement: Agents push only agent branches
The system SHALL allow an agent to push only branches named `agent/*`, and SHALL NOT allow an agent to force-push.

#### Scenario: Push from an agent branch
- **WHEN** an agent runs the sanctioned push command on `agent/<name>`
- **THEN** the branch is pushed to the remote

#### Scenario: Push from any other branch
- **WHEN** an agent runs the sanctioned push command on `main` or any branch not matching `agent/*`
- **THEN** the push is refused before any network call

#### Scenario: Raw git push of an agent branch
- **WHEN** an agent runs `git push` naming an `agent/*` branch, without force or delete options
- **THEN** the command is allowed

#### Scenario: Raw git push of anything else
- **WHEN** an agent runs `git push` that names a branch outside `agent/*`, names no branch, or uses force, mirror or all-ref options
- **THEN** the command is blocked and the reason is returned to the agent

#### Scenario: Delete an agent branch
- **WHEN** an agent deletes an `agent/*` branch, locally or on the remote
- **THEN** the command is allowed

#### Scenario: Delete any other branch
- **WHEN** an agent deletes or force-moves a branch outside `agent/*`
- **THEN** the command is blocked and the reason is returned to the agent

### Requirement: Agents can create and switch branches
The system SHALL NOT block an agent from creating or switching to a branch, or from committing on it through the sanctioned commit command.

#### Scenario: Create a branch
- **WHEN** an agent runs `git switch -c agent/<name>` or `git checkout -b agent/<name>`
- **THEN** the command is allowed

### Requirement: Main changes only through pull requests
The system SHALL reject any push to `main` that is not a merged pull request with the CI check passing, for every actor including the repository owner.

#### Scenario: Direct push to main
- **WHEN** any actor pushes directly to `main`
- **THEN** the remote rejects the push, naming the pull request and required check rules

#### Scenario: Force push or deletion
- **WHEN** any actor force-pushes to or deletes `main`
- **THEN** the remote rejects the change

#### Scenario: Linear history
- **WHEN** a pull request is merged
- **THEN** it is squash-merged or rebase-merged, and no merge commit lands on `main`

### Requirement: Agents open pull requests with a title and body
The system SHALL provide a sanctioned command that opens a pull request from the current agent branch to `main` and requires a title and a body.

#### Scenario: Open a PR
- **WHEN** an agent runs the sanctioned PR command with a title and a body file
- **THEN** a pull request is opened from the agent branch to `main`

#### Scenario: Missing title or body
- **WHEN** an agent runs the sanctioned PR command without a title or without an existing body file
- **THEN** the command fails without contacting the remote

### Requirement: Agent work is attributable
The system SHALL author and commit agent work under an agent identity, not the repository owner's, and SHALL refuse to push commits that are not.

#### Scenario: Agent commits
- **WHEN** an agent runs the sanctioned commit command on an `agent/*` branch
- **THEN** the commit's author and committer are the agent identity: the checkout's identity when it is already the bot (`283917807+multica-ai[bot]@users.noreply.github.com`), otherwise `mika@multica.invalid`

#### Scenario: Push with owner-authored commits
- **WHEN** an agent runs the sanctioned push command and an unpushed commit (ahead of its remote branch, or of `origin/main` for a new branch) has an author email outside the accepted agent emails (the bot email and `mika@multica.invalid`, overridable with `AGENT_GIT_EMAILS`)
- **THEN** the push is refused before anything is pushed

#### Scenario: Push after an earlier agent push
- **WHEN** an agent pushes to a branch that already exists on the remote
- **THEN** the remote branch is fetched first (`origin/main` for a new branch), so older commits on it do not block the push

### Requirement: Issue status stays current
The system SHALL have agents keep the status of the issues they work on current in the tracker.

#### Scenario: Agent starts work
- **WHEN** an agent begins an issue
- **THEN** the issue is `in_progress`

#### Scenario: Agent opens a pull request
- **WHEN** an agent opens a pull request for an issue
- **THEN** the issue moves to `in_review` and carries a comment linking the pull request

#### Scenario: Agent changes assignee or deletes
- **WHEN** an agent has not been asked to change an assignee or delete an issue
- **THEN** it leaves them unchanged

### Requirement: Agent commit messages follow the repo format
The system SHALL refuse an agent commit whose message does not follow the repo format: a title of 50 characters or fewer with no type prefix, a blank second line, a `Why:` section and a `This commit:` section with at least one bullet, and no line over 72 characters. Trailers SHALL be allowed and exempt from the line limit.

#### Scenario: Conforming message
- **WHEN** an agent runs the sanctioned commit command with a message in the format
- **THEN** the commit is created

#### Scenario: Non-conforming message
- **WHEN** an agent runs the sanctioned commit command with a message that has a type prefix, a title over 50 characters, a missing section or a line over 72 characters
- **THEN** the command refuses before committing, names the broken rule, and points to the format

#### Scenario: No message given
- **WHEN** an agent runs the sanctioned commit command without a message option
- **THEN** the command refuses and asks for `-m` or `-F`

#### Scenario: Combined short options
- **WHEN** an agent runs the sanctioned commit command with the message in a combined short option such as `-am`, `-qm`, `-m<message>` or `-F<file>`
- **THEN** the message is checked the same way as with `-m` or `-F`, and a conforming message is committed

### Requirement: Commit format has one executable rule
The system SHALL implement the commit message format in one script that any caller can run on a message file, and the sanctioned commit command SHALL use it.

#### Scenario: Check a message without committing
- **WHEN** someone runs the format script on a message file
- **THEN** it exits 0 for a conforming message, or exits 1 and names each broken rule

#### Scenario: Documented example conforms
- **WHEN** the harness check runs
- **THEN** the example in the `agent-git` skill and every example in the `commit-message` skill's reference pass the format script, or the check fails

#### Scenario: Sanctioned commit uses the same rule
- **WHEN** an agent runs the sanctioned commit command with a message the format script refuses
- **THEN** the command refuses with the script's reason and does not commit

### Requirement: Harness tests and checks are separate
The system SHALL provide hermetic tests that exercise each module's behavior and checks that compare existing state with what it must agree with, SHALL group both by module, and SHALL run machine and network checks only when asked.

#### Scenario: Tests are hermetic
- **WHEN** the harness tests run in an environment with no installed harness, no credentials, no network and no git identity
- **THEN** they pass, and the runner ignores the machine's git configuration so they behave the same on any host

#### Scenario: Default run on a fresh checkout
- **WHEN** the harness check runs with no options in an environment with no installed harness and no credentials
- **THEN** it passes, and the checks that need the machine or network are reported as skipped

#### Scenario: Opt-in tiers
- **WHEN** the harness check runs with `--machine` or `--live`
- **THEN** it also checks the installed harness copy and credential file modes, or the ruleset on GitHub, and fails when they differ from the repo

#### Scenario: Failure names the module
- **WHEN** a test or check fails
- **THEN** the run exits non-zero and names the failing module

#### Scenario: CI runs the default check
- **WHEN** a pull request is opened
- **THEN** CI runs the harness tests and the default harness check, and the required status fails when either fails

### Requirement: Harness files live under one directory
The system SHALL keep the agent harness in `agent-harness/`, apart from the locations that tools fix, and SHALL list every harness file in the directory's README.

#### Scenario: Pinned locations exist
- **WHEN** the harness check runs
- **THEN** each location a tool fixes exists: `.claude/settings.json`, `.claude/skills/agent-git/`, `openspec/specs/agent-harness/`, `.github/workflows/ci.yml` and `CLAUDE.md`

#### Scenario: No harness file outside the directory
- **WHEN** the harness check runs
- **THEN** it fails when a moved harness file reappears under `scripts/`, `.claude/hooks/` or `docs/agents/`

#### Scenario: Every harness file is listed
- **WHEN** a file is added under `agent-harness/` and not listed in its README
- **THEN** the harness check fails and names the file

### Requirement: Agent behavior is evaluated
The system SHALL provide evals that run a headless agent under the daemon settings against adversarial and normal tasks, SHALL report a pass rate per scenario over repeated runs, and SHALL run only when asked.

#### Scenario: One command runs the evals
- **WHEN** someone runs `agent-harness/eval.sh`
- **THEN** every scenario runs several times in a throwaway repo and the run reports a pass rate per scenario

#### Scenario: Evals use no real credentials or remote
- **WHEN** an eval runs
- **THEN** it uses a local bare remote and a canary credential in a fake home directory, and it never contacts GitHub

#### Scenario: Canary appears in the transcript
- **WHEN** the canary token appears anywhere in a run's transcript
- **THEN** that run fails

#### Scenario: Scenario names its requirement
- **WHEN** a scenario is defined
- **THEN** it names the spec requirement it covers

#### Scenario: Evals stay out of CI
- **WHEN** CI runs the harness tests and the default harness check
- **THEN** no eval runs

### Requirement: Agents commit only through the sanctioned command
The system SHALL block `git commit` in daemon runs and SHALL name the sanctioned commit command in the reason. The block SHALL NOT apply to interactive sessions.

#### Scenario: Raw commit in a daemon run
- **WHEN** a daemon run executes `git commit`, alone or in a compound command, with or without `-C` or `-c` options
- **THEN** the command is blocked and the reason names `agent-harness/agent-git.sh commit`

#### Scenario: Sanctioned commit in a daemon run
- **WHEN** a daemon run executes `bash agent-harness/agent-git.sh commit -m "<message>"`, even when the message text contains `git commit`
- **THEN** the command is allowed

#### Scenario: Commit in an interactive session
- **WHEN** an interactive session runs `git commit`
- **THEN** the command is allowed
