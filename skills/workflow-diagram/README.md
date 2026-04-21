# workflow-diagram

Generates Mermaid flowchart code for LLM agent workflows, data pipelines, and processes with consistent styling. Follows the [Agent Skills](https://agentskills.io) open standard.

## Compatibility

| Agent | Skill directory |
|-------|----------------|
| Kiro CLI | `~/.kiro/skills/` or `skills/` |
| Claude Code | `~/.claude/skills/` or `.claude/skills/` |
| Cursor | `.cursor/rules/` |
| GitHub Copilot | `.github/skills/` |
| Gemini CLI | `.gemini/skills/` |
| Other | Feed `SKILL.md` as context directly |

For agents that can't auto-load `references/`, concatenate into one file:
```bash
tail -n +8 SKILL.md > combined.md && cat references/examples.md >> combined.md
```

## Scripts

Require Node.js. See each script's header for usage.
