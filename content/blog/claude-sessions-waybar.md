---
title: Monitoring Claude Code Sessions in NixOS + Waybar
date: 2026-03-10
tags: nix, linux, hyprland, waybar, claude-code
---

# Monitoring Claude Sessions NixOS + Waybar

So like everyone else these days, I've been using Claude Code a lot and have gotten to the point where I run multiple claude code sessions in parallel. One problem that I ran into quickly is understanding quickly which claudes are happily chugging along and which ones need my attention. I gave a try to some of the dashboard apps out there and found them all to be too much. I don't want another app that i have to watch, I want to work in the terminal. I'm also a hyperland + waybar user on nixos so I would like to stay in that development environment as much as possible.

Working with claude, we came up with a waybar module that shows a count of all the claude session, divided into idle, processing, and needs attention.

So `1 2 1` would mean I have one claude session that is idle, two that are working on something, and one that needs input from me.

In addition I have a notification that pops up when a session needs attention with the name of the project that it's in, so I know pretty much right away when a claude needs permission to do something or has a plan ready for my review.

![Waybar showing the Claude module with session counts](placeholder)
![Notification showing the Claude that needs attention](placeholder)

## The Stack

My desktop runs [NixOS](https://nixos.org/) with
[home-manager](https://github.com/nix-community/home-manager) for dotfiles
management, [Hyprland](https://hyprland.org/) as the Wayland compositor, and
[Waybar](https://github.com/Alexays/Waybar) as the status bar. The color theme
is [Catppuccin Frappe](https://github.com/catppuccin/catppuccin).

The key integration point is that Waybar supports
[custom modules](https://github.com/Alexays/Waybar/wiki/Module:-Custom) — you
give it a script, it runs it on an interval, and it renders the JSON output.
That's all we need.

## Architecture

There are three pieces:

1. **Polling script** (`claude-waybar.sh`) — runs every 3 seconds, finds active
   Claude processes, reads their JSONL transcripts to determine state
2. **Notification hook** (`claude-notify.sh`) — a Claude Code hook that fires on
   events, creates marker files for permission prompts, and sends desktop
   notifications
3. **Waybar config + CSS** — a custom module definition in Nix and
   Catppuccin-themed styling

The data flow looks like this:

```
Claude process
  → /proc/PID/cwd (get project directory)
  → encode path: /home/john/project → -home-john-project
  → ~/.claude/projects/-home-john-project/*.jsonl (find latest transcript)
  → parse last event → determine state (idle / processing / attention)
```

The notification hook provides a push-based bridge for one specific case:
permission prompts. When Claude needs approval, the hook creates a marker file
that the polling script checks. This avoids having to parse the full transcript
to detect pending permission requests.

## State Detection

The core logic reads the last few lines of a session's JSONL transcript and
classifies the state based on the most recent event:

- **Last event is `assistant` with no `tool_use`** — the model finished
  responding and is waiting. This is **idle**.
- **Last event is `assistant` with `tool_use`** — the model wants to run a tool.
  If there's an attention marker from the notification hook, this means a
  permission prompt is waiting: **attention**. Otherwise it's still
  **processing**.
- **Last event is `user`** — either a tool result was submitted or the user sent
  a new message. The session is **processing**.

Here's the `get_session_status()` function:

```bash
get_session_status() {
    local cwd="$1"
    local encoded
    encoded=$(echo "$cwd" | tr '/' '-')
    local project_dir="$HOME/.claude/projects/${encoded}"
    local marker="$ATTENTION_DIR/$encoded"

    [[ ! -d "$project_dir" ]] && echo "idle" && return

    # Find most recent .jsonl file
    local jsonl
    jsonl=$(ls -t "$project_dir"/*.jsonl 2>/dev/null | head -1)
    [[ -z "$jsonl" ]] && echo "idle" && return

    # Read last 20 lines, find last assistant or user event
    local last_type last_has_tool_use
    eval "$(tail -20 "$jsonl" | while IFS= read -r line; do
        echo "$line" | jq -r '
            select(.type == "assistant" or .type == "user") |
            "last_type=\(.type) last_has_tool_use=\(
                if .type == "assistant" then
                    ([.message.content[]? |
                      select(.type == "tool_use")] | length > 0)
                else false end
            )"' 2>/dev/null
    done | tail -1)"

    if [[ "$last_type" == "assistant" \
          && "$last_has_tool_use" == "true" ]]; then
        if [[ -f "$marker" ]]; then
            echo "attention"
        else
            echo "processing"
        fi
    elif [[ "$last_type" == "assistant" \
            && "$last_has_tool_use" == "false" ]]; then
        rm -f "$marker"
        echo "idle"
    else
        rm -f "$marker"
        echo "processing"
    fi
}
```

The polling script wraps this by iterating over all running `claude` processes
via `pgrep`, reading each one's working directory from `/proc/PID/cwd`, and
aggregating the counts. The final output is Waybar JSON with Pango color markup:

```bash
idle_text="<span color=\"#8caaee\">${idle_count}</span>"
if [[ $attention_count -gt 0 ]]; then
    attention_text="<span color=\"#ef9f76\">${attention_count}</span>"
else
    attention_text="0"
fi
text=" ${idle_text} ${processing_count} ${attention_text}"
```

Blue (`#8caaee`) for idle counts, peach (`#ef9f76`) for attention — both from
the Catppuccin Frappe palette.

## The Notification Hook

Claude Code supports [hooks](https://docs.anthropic.com/en/docs/claude-code/hooks)
— shell commands that run in response to events. The `Notification` hook fires
when Claude sends a notification, including permission prompts.

The hook script is straightforward:

```bash
#!/usr/bin/env bash
# Claude Code notification hook

export PATH="/etc/profiles/per-user/john/bin:$PATH"

INPUT=$(cat)
TYPE=$(echo "$INPUT" | jq -r '.notification_type // "unknown"')
CWD=$(echo "$INPUT" | jq -r '.cwd // "unknown"')
PROJECT=$(basename "$CWD")

ATTENTION_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/claude-attention"

case "$TYPE" in
    permission_prompt)
        mkdir -p "$ATTENTION_DIR"
        echo "$CWD" | tr '/' '-' \
            | xargs -I{} touch "$ATTENTION_DIR/{}"
        notify-send -t 15000 -a "Claude Code" \
            "Claude [$PROJECT]" "Needs Input"
        ;;
    *)
        notify-send -t 15000 -a "Claude Code" \
            "Claude [$PROJECT]" "Task Complete"
        ;;
esac
```

It receives JSON on stdin with fields like `notification_type`, `cwd`, and
`message`. For permission prompts, it creates a marker file in
`$XDG_RUNTIME_DIR/claude-attention/` (a tmpfs, so markers don't survive
reboots). The polling script checks for these markers and cleans them up when
the session moves past the permission prompt.

Register the hook in `~/.claude/settings.json`:

```json
{
  "hooks": {
    "Notification": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "/path/to/claude-notify.sh",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

## Waybar Configuration

The custom module definition is minimal. Here it is in Nix (home-manager):

```nix
"custom/claude" = {
  exec = "/home/john/dotfiles/scripts/claude-waybar.sh";
  return-type = "json";
  format = "{} ";
  interval = 3;
  tooltip = true;
};
```

Add `"custom/claude"` to whichever module list you want it in (I put it in
`modules-left` after workspaces).

The CSS uses Catppuccin color variables and hides the module entirely when
there are no active sessions:

```css
#custom-claude {
  color: @text;
  padding: 0 4px;
}

#custom-claude.empty {
  padding: 0;
  margin: 0;
}
```

The `empty` class comes from the script — when `pgrep` finds no Claude
processes, it outputs `{"text": "", "tooltip": "", "class": "empty"}`, and
the module collapses to zero width.

![Waybar module showing different states: idle, processing, and attention](placeholder)

## Wrapping Up

The whole thing is about 100 lines of bash across two scripts, plus a few lines
of Nix config and CSS. It works with any waybar setup — you don't need NixOS or
home-manager, just point the custom module at the script.

The scripts live in my [dotfiles repo](https://github.com/john-s3/dotfiles)
if you want to grab them.
