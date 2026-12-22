# Reference: Commit Message Examples

Each example follows the format the commit wrapper enforces.

## Feature addition

```
T-12 Add webhook retries with a dead-letter queue

Why:

Webhook consumers reported missed events during deploys. The load
balancer returned 502s during rolling restarts and nothing retried.

This commit:

- Add exponential backoff: 3 retries, 30s maximum delay.
- Route exhausted messages to a dead-letter queue.
- Add a replay endpoint for the ops team.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
```

## Structural change with reasoning

```
T-31 Split the user service into auth and profile

Why:

One service handled authentication and profile CRUD, so an auth
deploy risked profile regressions. Separate services let each team
own its domain.

This commit:

- Extract auth (tokens, sessions) from the user service.
- Move profile CRUD to its own service.
- Share common types through a user-types package.
- Update API gateway routing.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
```

## Small change

```
T-7 Fix typo in README install steps

Why:

The install command named a package that does not exist.

This commit:

- Correct the package name in the README.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
```

## Style notes

- Title: ticket key, then an imperative summary. 50 characters or fewer in all. No `type:` prefix.
- Why: the motivation. Do not restate the changes.
- This commit: bullets, only uncommitted work.
- Wrap at 72 characters. Trailers are exempt.
- Summarize by area. Do not list every file.
