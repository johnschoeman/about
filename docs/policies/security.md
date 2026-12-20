# Security

Constraints for this project. These are non-negotiable.

## Data Handling

- NEVER commit secrets to git — this is a public portfolio site with no server-side credentials, but Netlify tokens/API keys must stay in environment variables if ever introduced
- Sanitize any user-supplied or externally-sourced content rendered into the DOM to prevent XSS (currently no user input exists, but blog content is rendered as HTML from markdown — keep the markdown renderer from executing arbitrary HTML/script)
- NEVER hardcode API keys or deploy tokens in source files

## Project-Specific

- This is a static, client-side-rendered site with no backend, database, or auth — most standard web security rules (SQLi, session handling, JWT validation) don't apply here
- Netlify build config (`netlify.toml`, `netlify.sh`) controls deploy — treat changes to it as deploy-affecting, confirm with user before modifying
