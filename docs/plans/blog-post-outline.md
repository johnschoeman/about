# Blog Post Outline: Lessons From Rolling Out AI Coding Tools

One post. Sections are the ideas from the interview. Draft later.

## Working Title

What I learned rolling out AI coding tools to an engineering org.

## Rules

- No dollar figures, customer names, colleague names, or internal repo names.
- Publish counts and percentages only when cleared.
- Write from experience. Each section states a claim, then evidence.

## Sections

1. **Defaults beat documentation.** Docs and announcement links did not change behavior. Auto-installed plugins, preset settings, and in-person training did.
2. **Default to Sonnet and Haiku.** Most orgs run the most expensive model for everything. Set cheaper models and lower effort as the default, raise them when needed. Opus costs about 5x.
3. **Review capacity is the limit.** Code generation got faster; review did not. Build review tooling, and invest in harnesses, devops, and testing.
4. **Limiting AI slop.** Tools only work if the person values checking the output. Norm: you ship it, you own it. Make the right behavior the default path.
5. **A CI review agent that uses your own standards.** Blocking versus advisory, pre-supplied fix prompts, critical bugs caught.
6. **Plugins as distribution.** Skills, context, and training that install with zero setup. Versioned publishing pipeline.
7. **Guardrails that are enforced.** Hooks that block destructive commands versus policy documents.
8. **Running a pilot.** What a 10-developer cohort taught: structure beats tool access.

## Decisions

- Lead section: Defaults beat documentation. The rest of the post builds on it.
- Numbers: none published. `gen-ai-role-metrics.md` has no cleared values. The ~5x model cost ratio stays as a rough comparison.
- Location: blog module exists. Draft is `content/blog/rolling-out-ai-coding-tools.md`, not yet registered in `blog_posts.rs`.
