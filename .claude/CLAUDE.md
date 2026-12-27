# ~/.claude/CLAUDE.md

## Figures

After generating or updating a figure file, show it to me with:

```bash
figview "<figure path>"
```

## Comments in the code

Comments in the code is a smell. We should avoid them and instead write code that tells the story.

## Subagent models

Subagents default to sonnet. When a subagent reviews work (code review, plan review, verifying findings), pass `model: "opus"` on the Agent call.

## Cloudflare

When interacting with Cloudflare, use the cf CLI unless the project has a Wrangler configuration file.

## Dotfiles

In `~/dotfiles`, commit and push directly to `master`. Never create a branch or pull request there.
