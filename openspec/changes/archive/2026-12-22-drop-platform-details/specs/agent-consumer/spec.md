# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: The agent skill calls the platform wrapper`
- TO: `### Requirement: The agent skill names the commit wrapper`

## MODIFIED Requirements

### Requirement: The repo declares its agent rules in a profile
The system SHALL carry `.agent/profile.json` at the repo root, and every path the profile names SHALL exist in the repo.

#### Scenario: Valid profile
- **WHEN** the agent profile check runs on this checkout
- **THEN** it reports the profile valid and its paths present

#### Scenario: Missing referenced file
- **WHEN** the profile names a ruleset or skill path that does not exist
- **THEN** the profile check fails and names the file and field

### Requirement: The agent skill names the commit wrapper
The system SHALL have `.claude/skills/agent-git/SKILL.md` direct agents to commit, push and open pull requests only through the wrapper command given in their agent instructions, and SHALL name no wrapper script of its own.

#### Scenario: Wrapper path in the skill
- **WHEN** the skill's commit, push and pull request steps are read
- **THEN** each says to run the wrapper command from the agent instructions

#### Scenario: No in-repo wrapper
- **WHEN** the skill is read
- **THEN** it names no wrapper script inside this repo

## ADDED Requirements

### Requirement: Tracked files name no machine-local path
The system SHALL keep absolute home-directory paths out of tracked files, other than OpenSpec files and blog posts.

#### Scenario: Search for a home path
- **WHEN** a search for an absolute home-directory path runs over tracked files outside `openspec/` and `content/blog/`
- **THEN** it finds nothing
