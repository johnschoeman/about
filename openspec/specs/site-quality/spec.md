# site-quality Specification

## Purpose

Quality bars for the live site: Lighthouse scores, layout at supported widths and link-preview metadata.

## Requirements

### Requirement: Lighthouse scores meet targets
The system SHALL score at least 90 for performance and 100 for accessibility, best practices and SEO, on mobile and desktop, for each route: `/`, `/about`, `/blog`, `/blog/hello-world`, `/doodles`, `/doodles/increment`, `/work_history`, `/resume`.

#### Scenario: Audit a release build
- **WHEN** `devenv shell -- lighthouse` runs against a release build
- **THEN** reports exist in `.local/lighthouse/` and every score meets its target

#### Scenario: Audit production
- **WHEN** Lighthouse runs against the live site after a deploy
- **THEN** every score meets its target

### Requirement: No layout breakage
The system SHALL render every route at 375, 768 and 1280 px widths with no horizontal scroll, overlap or clipped content, and with usable tap targets.

#### Scenario: Narrow width
- **WHEN** any route is viewed at 375 px
- **THEN** the page does not scroll horizontally and every link and button is tappable

#### Scenario: Tablet width
- **WHEN** the header is viewed at 768 px
- **THEN** its title and links stay on one line without overflow

### Requirement: Pages carry link-preview metadata
The system SHALL include a title, a description and Open Graph tags in the HTML, and a `robots.txt` that allows crawling.

#### Scenario: Preview tags
- **WHEN** the HTML at `/` is read
- **THEN** `og:title`, `og:description`, `og:url` and a meta description are present
