# Reference: Commit Message Examples

Examples showing the right style and level of detail for different types of changes.

---

## `.claude/references/commit-message.md`

Optional, override-only. A repo following the standard format below doesn't need this file at
all. When present, it states only what differs from the standard — most commonly a ticket-ID
convention. Without a `Ticket ID Convention` section, the skill takes the key from the branch name. Expected shape:

```markdown
# Commit Message Conventions — Local Overrides

## Ticket ID Convention
<instructions for deriving/requiring a ticket ID, or omit this section if none applies>

## Style Overrides
<deviations from the Evolv standard title/Why/This-commit format, or omit if none>
```

Both sections are optional; include only the ones that apply. `commit-message` reads this file as
free-form prose — the headers are a convention for humans and for `repo-setup`'s audit, not a
schema the skill parses strictly.

---

## Feature addition

```
Add webhook retry logic with dead-letter queue

Why:

Webhook consumers were reporting missed events during deploy windows.
Investigation showed 502s from the load balancer during rolling
restarts weren't being retried.

This commit:

- Add exponential backoff with 3 retries, max 30s delay
- Route exhausted messages to dead-letter queue instead of silent drop
- Add DLQ replay endpoint for ops team

AI-Generated-By: Claude Code (Claude Sonnet 5)
```

## Structural change with reasoning

```
Split user service into auth and profile services

Why:

The user service was handling both authentication and profile CRUD,
making it hard to deploy auth changes without risking profile
regressions. Separate services let each team own their domain.

This commit:

- Extract auth service (tokens, sessions) from user service
- Move profile CRUD to standalone profile service
- Create shared @org/user-types package for common types
- Update API gateway routing

AI-Generated-By: Claude Code (Claude Sonnet 5)
```

## With ticket prefix

```
EX-234 Add rate limiting to public API endpoints

Why:

Monitoring showed several API consumers exceeding reasonable request
volumes, causing latency spikes for other tenants.

This commit:

- Add token bucket rate limiter middleware
- Configure per-endpoint limits in rate-limits.yml
- Return 429 with Retry-After header on limit exceeded

AI-Generated-By: Claude Code (Claude Sonnet 5)
```

## Several tickets

The lead key leads the title. Extra keys go on one `Refs:` line above the trailer. Add the line only when the contributor names the tickets.

```
EX-234 Add rate limiting to public API endpoints

Why:

Monitoring showed several API consumers exceeding reasonable request
volumes, causing latency spikes for other tenants.

This commit:

- Add token bucket rate limiter middleware
- Return 429 with Retry-After header on limit exceeded

Refs: EX-240, EX-251
AI-Generated-By: Claude Code (Claude Sonnet 5)
```

## Trivial change (title only is fine)

```
Fix typo in README installation instructions

AI-Generated-By: Claude Code (Claude Sonnet 5)
```

---

## Style notes

- **Title:** imperative mood, capitalize first letter, no period, max 60 chars
- **Why:** motivation — the problem being solved, not a restatement of the changes
- **This commit:** what actually changed — bullet points for multiple changes,
  prose for single changes
- **Wrap** body text at 80 chars
- **Don't** list every file touched — summarize by area
- **Don't** include `commit-msg.txt` in the change description
- **Attribution:** end every message with an `AI-Generated-By: <Harness> (<Model>)`
  trailer, separated from the body by a blank line. Add no other attribution line
