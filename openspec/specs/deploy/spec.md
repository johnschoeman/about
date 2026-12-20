# deploy Specification

## Purpose

How the site is built and served on Netlify: release build, routes, assets and compression.

## Requirements

### Requirement: Netlify configuration is consistent
The system SHALL configure Netlify to build with `netlify.sh` and publish `dist/`, the directory Trunk writes.

#### Scenario: Config agrees
- **WHEN** `netlify.toml` and `netlify.sh` are read
- **THEN** the build command is `netlify.sh`, the script installs `trunk` and `tailwindcss`, and the publish directory is `dist`

### Requirement: Production is a release build
The system SHALL deploy the output of `trunk build --release`.

#### Scenario: Production bundle size
- **WHEN** the live WASM bundle is fetched without compression
- **THEN** it is under 2 MB

### Requirement: Every route works on a direct request
The system SHALL return 200 for each route and static asset on a direct request, not only after client-side navigation.

#### Scenario: Deep link
- **WHEN** a client requests `/about`, `/blog`, `/blog/hello-world`, `/doodles`, `/doodles/increment`, `/work_history` or `/resume`
- **THEN** the response is 200 and serves the app

#### Scenario: Static assets
- **WHEN** a client requests `/resume.pdf` or `/robots.txt`
- **THEN** the response is 200

### Requirement: Responses are compressed
The system SHALL serve the HTML and the WASM bundle compressed when the client accepts it.

#### Scenario: Brotli
- **WHEN** a client requests `/` or the WASM bundle with `Accept-Encoding: br`
- **THEN** the response has `Content-Encoding: br`
