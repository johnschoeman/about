# Spec Delta

## ADDED Requirements

### Requirement: The repo lists what the agent can do
The system SHALL carry `docs/agents/capabilities.md` with granted, planned and denied capability tables. The list is exhaustive: a capability that is not listed is not granted.

#### Scenario: Tables present
- **WHEN** a reader opens `docs/agents/capabilities.md`
- **THEN** it holds a granted, a planned and a denied table
- **AND** it states that a capability not listed is not granted

#### Scenario: Unlisted capability
- **WHEN** the agent needs something the list does not grant
- **THEN** the agent reports the need on the issue and does not attempt it

### Requirement: Each capability row can be checked
The system SHALL give every granted row a command or tool that proves the capability and every planned row a ticket link.

#### Scenario: Granted row
- **WHEN** a row is in the granted table
- **THEN** it names the command or tool that uses the capability

#### Scenario: Planned row
- **WHEN** a row is in the planned table
- **THEN** it links the ticket that will deliver it

### Requirement: Grants change the list in the same change
The system SHALL update `docs/agents/capabilities.md` in the same change that grants or removes an agent capability.

#### Scenario: New capability granted
- **WHEN** a change grants the agent a new capability
- **THEN** that change moves its row to the granted table with a proof command

### Requirement: Agent runs links the capabilities list
The system SHALL link `docs/agents/capabilities.md` from the `CLAUDE.md` "Agent runs" section.

#### Scenario: Link present
- **WHEN** the "Agent runs" section is read
- **THEN** it links the capabilities list and says the list is exhaustive
