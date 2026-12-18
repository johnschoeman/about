---
title: Managing Claude Code Sessions with Waybar and Mako
date: 2026-03-10
tags: linux, hyprland, waybar, claude-code
---

# Managing Claude Sessions with Waybar and Mako

So like everyone else these days, I've been using Claude Code a lot and have gotten to the point where I run multiple sessions in parallel. One problem I ran into quickly is understanding which claudes are happily chugging along and which ones need my attention. I tried some of the dashboard apps out there and found them all to be too much. I don't want another app to watch, I want to work in the terminal. I'm a Hyprland + Waybar user so I'd like to stay in that environment as much as possible.

Working with claude, we came up with a waybar module that shows a count of all claude sessions divided into idle, processing, and needs attention. So `1 2 1` means one idle, two processing, one waiting for input. On top of that, a desktop notification pops up with the project name whenever a session needs attention, so I know right away which claude to switch to.

![Waybar showing the Claude module with session counts](placeholder)
![Notification showing the Claude that needs attention](placeholder)

## How It Works

There are two pieces: a [polling script](GIST_URL_WAYBAR) and a [notification hook](GIST_URL_NOTIFY).

The polling script runs every 3 seconds via a Waybar custom module. It finds Claude processes with `pgrep`, reads each working directory from `/proc/PID/cwd`, encodes the path to locate the JSONL transcript under `~/.claude/projects/`, and parses the last event to classify state. Counts get output as Waybar JSON with Pango color markup — blue for idle, peach for attention (Catppuccin Frappe palette).

The notification hook is a [Claude Code hook](https://docs.anthropic.com/en/docs/claude-code/hooks) that fires on events. On a permission prompt it creates a marker file in `$XDG_RUNTIME_DIR` and sends a desktop notification via `notify-send` with the project name. On task completion it just sends the notification. The polling script checks for these markers and cleans them up once the session moves on.

## State Detection

The session state comes from the last event in the JSONL transcript:

- **idle** — last event is `assistant` with no `tool_use`. The model finished and is waiting.
- **processing** — last event is `user` (tool result or new message), or `assistant` with `tool_use` and no attention marker.
- **attention** — last event is `assistant` with `tool_use` and an attention marker exists. A permission prompt is waiting.

## Setup

Point a Waybar custom module at the polling script:

```json
"custom/claude": {
  "exec": "/path/to/claude-waybar.sh",
  "return-type": "json",
  "format": "{} ",
  "interval": 3,
  "tooltip": true
}
```

Register the notification hook in `~/.claude/settings.json`:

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

This works with any Waybar setup — just point the custom module at the script.

## Wrapping Up

About 100 lines of bash across two scripts. Full source is linked above as gists, and also lives in my [dotfiles repo](https://github.com/johnschoeman/dotfiles).
