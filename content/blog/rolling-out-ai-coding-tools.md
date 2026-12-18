---
title: What I Learned Rolling Out AI Coding Tools to an Engineering Org
date: 2026-12-18
tags: ai, claude-code, engineering, tooling
---

# What I Learned Rolling Out AI Coding Tools to an Engineering Org

This year I spent my time getting AI coding tools into the hands of an engineering org. Most of what I expected to matter did not. A few things I almost skipped mattered most.

Each section below is a claim, then what I saw.

## Defaults beat documentation

Nobody changed behavior because I wrote a doc or posted a link in an announcement channel. People read the announcement, agreed with it, and kept working the way they already did.

Three things did change behavior:

- Plugins that install automatically.
- Settings that arrive preconfigured.
- In-person training, where people watched someone else use the tools on real work.

If the right setup requires a person to take a step, most people will not take it. Move the setup into the default path.

## Default to the cheaper models

Most orgs run the most expensive model for everything. It feels safe. It is also wasteful.

Set a cheaper model and lower reasoning effort as the default. Let people raise them when a task needs it. The most capable model costs roughly five times as much as the mid-tier one, and most daily work does not need it.

The default does the work here, as in the previous section. People rarely change the model picker, so whatever you preset is what the org runs.

## Review capacity is the limit

Code generation got faster. Review did not.

More code per developer means more pull requests, and the same number of people reading them. The bottleneck moved from writing to reviewing.

Spend on the parts that absorb that load:

- Review tooling.
- Test suites that catch regressions without a human.
- Harnesses and devops that make a change safe to ship.

Tools that write code faster are only useful if the rest of the pipeline can keep up.

## Limiting AI slop

AI tools only help when the person using them values checking the output. Someone who pastes without reading creates work for everyone downstream.

The norm that worked: you ship it, you own it. It does not matter who or what typed the code. The author answers for it in review.

A norm alone is weak. Pair it with defaults that make the right behavior the easy path: tests run by default, review feedback arrives before a human looks, standards load into the tool without anyone asking.

## A CI review agent that uses your own standards

I put a review agent in CI. It reads the same standards the team already wrote, so its feedback matches what a human reviewer would say.

Design choices that mattered:

- **Blocking versus advisory.** Repos choose. Advisory builds trust first. Blocking comes once the findings prove accurate.
- **Pre-supplied fix prompts.** Each finding comes with a prompt the author can hand straight to their coding tool. The fix takes one step instead of a context switch.
- **Real catches.** It found critical bugs that would have shipped. A few of those early catches did more for adoption than any pitch.

## Plugins as distribution

A plugin bundles skills, context, and training material. It installs with zero setup.

This solved the distribution problem from the first section. A new hire gets the same tooling and the same standards as everyone else on day one. An improvement ships once and reaches everyone.

Publish plugins through a versioned pipeline. Versions let you roll out a change, see what breaks, and roll back.

## Guardrails that are enforced

A policy document says what people should not do. A hook stops them from doing it.

Hooks that block destructive commands run on every tool call, whether or not the person read the policy. Write the rule as code where you can. Keep documents for the judgment calls that code cannot cover.

## Running a pilot

I ran a pilot with a cohort of about ten developers. Tool access was never the interesting variable. Every participant had the same tools.

What separated good outcomes from poor ones was structure: a shared way of working, a place to compare notes, and a clear expectation of what good output looks like. Access without structure produced uneven results.

Start small, give the group structure, and carry what works into the defaults for everyone else.

## Takeaways

- Change the default, not the documentation.
- Preset the cheaper model.
- Invest in review capacity before generation capacity.
- Make owning the output the norm.
- Enforce guardrails in code.
