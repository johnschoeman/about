## Why

Mika ran `git commit -am "..."` and the wrapper refused it with "pass the message with -m or -F". The parser only recognised `-m` as a separate argument. Agents and people use `-am` and `-qm` by habit.

## What Changes

- `agent-harness/agent-git.sh` reads the message from combined short options: `-am`, `-qm`, `-m<message>` and `-F<file>`.
- Six new tests in `agent-harness/tests/wrapper.sh`.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add one scenario to "Agent commit messages follow the repo format".

## Impact

- `agent-harness/agent-git.sh`, `agent-harness/tests/wrapper.sh`, spec. A bad message is still refused in every form.
