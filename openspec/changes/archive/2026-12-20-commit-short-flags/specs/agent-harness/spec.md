## MODIFIED Requirements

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
