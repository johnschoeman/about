# agent-secrets Specification

## Purpose

Rules for the credentials agents use and the secrets they must not read: where tokens live, how long they last, which deploy checks are read-only and the single list of protected secrets.

## Requirements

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
