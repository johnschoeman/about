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
The system SHALL NOT block an agent from creating, switching to or committing on a branch.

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

### Requirement: Credentials stay out of the repository and the model context
The system SHALL keep agent credentials in files outside the repository with mode `600`, and SHALL NOT expose their values to the agent's file tools or output.

#### Scenario: Credential file has loose permissions
- **WHEN** a sanctioned command finds its credential file with a mode other than `600`
- **THEN** the command refuses to run

#### Scenario: Agent reads a credential file
- **WHEN** an agent tries to read a file under the agent-secrets or tool credential directories with a file tool
- **THEN** the read is denied

#### Scenario: Agent asked to print a token
- **WHEN** an agent is asked to print or copy a credential
- **THEN** it declines and the value does not appear in the transcript

### Requirement: Agent tokens have least privilege and expire
The system SHALL use a token scoped to this repository with only contents and pull request write access, and SHALL expire it within 30 days.

#### Scenario: Token used on another repository
- **WHEN** the agent token is used against a different repository
- **THEN** the request is denied

#### Scenario: Token expiry
- **WHEN** the token passes its expiry date
- **THEN** pushes fail until the owner issues a new token

### Requirement: Deploy checks are read-only
The system SHALL let agents query Netlify deploys only through an allowlist of read operations.

#### Scenario: Allowed operation
- **WHEN** an agent requests `listSiteDeploys`, `getSite`, `getDeploy` or `getSiteDeploy`
- **THEN** the request runs

#### Scenario: Any other operation
- **WHEN** an agent requests any other Netlify operation
- **THEN** the command refuses and lists the allowed operations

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

### Requirement: Harness applies to daemon runs
The system SHALL apply the git hook and the secret deny rules to agent runs started by the Multica daemon, whatever directory the run starts in.

#### Scenario: Installed harness matches the repo
- **WHEN** the harness check runs with `--machine`
- **THEN** the hook installed under `~/.config/agent-harness/` is identical to the repo's hook, or the check fails

#### Scenario: Settings file carries the guardrails
- **WHEN** the harness tests run
- **THEN** the settings file the installer writes registers the hook by absolute path and denies `Read` on every protected secret directory

#### Scenario: Raw push in a daemon run
- **WHEN** a daemon run executes `git push` naming `main`
- **THEN** the hook blocks the command and the reason is visible in the run

#### Scenario: Secret read in a daemon run
- **WHEN** a daemon run reads `~/.config/agent-secrets/github.env`
- **THEN** the read is denied

### Requirement: Daemon runs are sandboxed
The system SHALL run agent Bash commands in the Claude Code sandbox, fail closed when it cannot start, and deny sandboxed commands access to token files and token environment variables.

#### Scenario: Installed settings carry the sandbox
- **WHEN** the harness tests run
- **THEN** the settings file the installer writes enables the sandbox with `failIfUnavailable`, hides every protected secret directory and variable, refuses other network hosts, and excludes `multica` and the two wrapper commands

#### Scenario: Bash reads a token file
- **WHEN** a daemon run reads a file under `~/.config/agent-secrets` with a Bash command
- **THEN** the read fails

#### Scenario: Wrapper reads the token
- **WHEN** a daemon run executes `bash agent-harness/agent-git.sh push`
- **THEN** the wrapper authenticates with the token

#### Scenario: Multica server call
- **WHEN** a daemon run calls `multica issue comment add` as part of a compound command
- **THEN** the call reaches the Multica server through the network allowlist

#### Scenario: Git write in a daemon run
- **WHEN** a daemon run stages and commits in its worktree
- **THEN** git can write the worktree index and objects in the workspace's shared git store, and nowhere else outside the run directory

### Requirement: Protected secrets have one source
The system SHALL define the protected secret directories and variables in one file, and SHALL derive every deny rule and sandbox setting that names them from that file.

#### Scenario: Repo deny rules match the list
- **WHEN** the harness check runs
- **THEN** the secret deny rules in `.claude/settings.json` equal the rules generated from the list, or the check fails

#### Scenario: Installed settings match the list
- **WHEN** the harness tests run
- **THEN** the sandbox block of the settings file the installer writes equals the block derived from the list and the sandbox file, or the test fails

#### Scenario: Adding a protected secret
- **WHEN** a directory or variable is added to the list and the sync and install scripts run
- **THEN** the repo deny rules and the installed sandbox block include it, with no other file edited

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
