# blog Specification

## Purpose

The blog: routes, index, post format, rendering and navigation.

## Requirements

### Requirement: Blog routes
The system SHALL serve a blog index at `/blog` and each post at `/blog/:slug`.

#### Scenario: Index route
- **WHEN** a reader opens `/blog`
- **THEN** the blog index renders with the list of posts

#### Scenario: Post route
- **WHEN** a reader opens `/blog/<slug>` for an existing post
- **THEN** the post renders

### Requirement: Blog navigation
The system SHALL link to `/blog` from the header in both the desktop and the mobile navigation.

#### Scenario: Header link
- **WHEN** a reader views the header at any width
- **THEN** a link to `/blog` is present

### Requirement: Blog index lists posts newest first
The system SHALL list each post with its date, its title linked to `/blog/<slug>`, and its tags, ordered newest first.

#### Scenario: Ordering
- **WHEN** the index lists two posts with different dates
- **THEN** the later date appears first

#### Scenario: Entry content
- **WHEN** a post appears in the index
- **THEN** its entry shows the date, a linked title and the tags

### Requirement: Posts are markdown with front matter
The system SHALL author posts as markdown files with front matter holding `title`, `date` and `tags`, and render the body as styled HTML.

#### Scenario: Front matter
- **WHEN** a post file is parsed
- **THEN** the title, date and tags come from the front matter and the front matter is removed from the body

#### Scenario: Post page
- **WHEN** a post renders
- **THEN** the title is an `h1`, the date and tags appear with it, and the body is rendered from markdown

### Requirement: Post typography is readable
The system SHALL style headings, code blocks, links and lists in post bodies so each is visually distinct.

#### Scenario: Prose styles
- **WHEN** a post contains a heading, a code block, a link and a list
- **THEN** each renders with distinct styling

### Requirement: Post content is not executable
The system SHALL NOT execute script or arbitrary HTML from post content.

#### Scenario: Raw HTML in markdown
- **WHEN** a post body contains a `<script>` tag
- **THEN** the script does not run
