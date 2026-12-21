## MODIFIED Requirements

### Requirement: Blog index lists posts newest first
The system SHALL list each post with its date, its title linked to `/blog/<slug>`, and its tags, ordered newest first. The system SHALL list each "writing and talks" entry below the posts with its date, its title linked to the external URL and its label, ordered newest first, in the same layout as the posts.

#### Scenario: Ordering
- **WHEN** the index lists two posts with different dates
- **THEN** the later date appears first

#### Scenario: Entry content
- **WHEN** a post appears in the index
- **THEN** its entry shows the date, a linked title and the tags

#### Scenario: Writing and talks ordering
- **WHEN** the "writing and talks" list has two entries with different dates
- **THEN** the later date appears first

#### Scenario: Writing and talks entry content
- **WHEN** an entry appears under "writing and talks"
- **THEN** its entry shows a `YYYY-MM-DD` date, a title linked to the external URL and its label
