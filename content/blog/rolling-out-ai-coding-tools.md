---
title: What I Learned Rolling Out AI Coding Tools to an Engineering Org
date: 2026-12-18
tags: ai, claude-code, engineering, tooling
---

# What I Learned Rolling Out AI Coding Tools to an Engineering Org

This year I was the gen AI tools specialist at a company of a little over 200 people. About 60 of them worked on the software: engineers, developers, QA and product managers. Within a few months of standing up Claude through Anthropic enterprise, the whole software team was using it.

These are notes on what worked, what did not, and what I would do differently.

## Review became the bottleneck

Code generation got faster. Review did not.

Across the org, pull requests went from a few dozen a week to more than 600. The number of people reading them stayed the same. Reviews got shallower, because no one has time to read 600 pull requests closely.

The fix was more AI, pointed at review. I put a review agent in CI. It reads the standards we wrote down, so its feedback matches what a human reviewer would say. We spent real time defining those standards and committed them in each git repository, with templates referenced from Confluence. In hindsight I would have put them in an agent-friendly context store instead.

We used the agent both ways, based on the maturity of the team. Once a team had tuned the review enough to trust it, we turned on blocking.

It found race conditions and misconfigured settings, but those were rare. Most findings were everyday drift: updates applied inconsistently, tests or docs left behind, the style guide ignored. A human reviewer gets tired of saying those things. The agent says them first, every time, so people can spend their attention on the judgment calls.

## Slop is a bad trade

Some developers embraced AI completely and went overboard on volume. Their work was hard to review and hard to collaborate on.

My rule of thumb: if you spend less human time making something than you expect other humans to spend reviewing it, you are making slop. For software that matters, that is a bad trade.

Left alone, an agent is very verbose. It will write maybe ten times more than the task needs. Guide it to cut and refine until the result is easy to review.

This is true of people too. A short piece usually takes longer to write than a long one, because you have to decide what matters. The old line about apologizing for a long letter because there was no time to write a short one says the same thing.

## Guardrails are not boundaries

With Claude's enterprise settings we enforced a small set of rules, such as deny rules on reading certain files. These are not a security boundary. An agent that wants to get around one usually can. They exist to keep agents on track more consistently.

Know the difference, and get your boundaries sorted separately. Boundaries are enforced outside the agent: branch protection on main branches, and role-based access to systems and services for each user.

Neither one covers craft. Build a culture of care. Developers still need to care about quality, even when they no longer write every line.

## What I got wrong first: announcing

I showed plugins off in team meetings and announced them in chat and email. Uptake stayed low. It took a long time before most people even noticed they existed.

What changed it was the review agent. It checks each commit message for the right ticket ID and a description a reviewer can use. When a message falls short, it suggests a better one and names the commit-message skill from the plugin. People started using the skill then, because it showed up at the moment they needed it.

If the right setup requires a person to go find it, most people will not. Put it in their path.

The rest of the rollout followed that:

- **Plugins.** Each working group had its own, for its shared skills and agents, kept to what was unique to the company. Where a community plugin already did the job, we used it after auditing it like any other external dependency. Plugins useful to everyone installed automatically, and team plugins installed for that team through groups managed in Anthropic's admin settings. We versioned them and kept release notes, but released by hand.
- **Training.** The content mattered less than the time. It got managers to block out a slot for everyone to learn the tools.
- **A pilot.** About ten developers, one representative from each of several teams, met weekly and shared what they had learned. I wrote down the highlights and sent them to the wider engineering department.

## Watch the few who override the default

We set Sonnet at low effort as the default. Most of the work ran on it, and most daily work did not need more.

A few individuals switched to Opus or Fable and used it for everything. They also never cleared or compacted their sessions, so each long session carried its whole history on a large model. That small group drove most of the usage of the larger models.

The default decided what most people used. The cost sat with the few who overrode it. If you want to manage spend, look at those people first, and teach them to clear and compact.

## Takeaways

- Put tools in people's path. Announcements did not move anyone.
- Plan for review before generation outruns it.
- Spend less review time than it took to write, or cut it.
- Guardrails steer agents. Put boundaries outside them.
