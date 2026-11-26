# ktq-skills

Personal Claude Code plugin that bundles my skills.

## Install (Claude Code)

```
/plugin marketplace add quockhuongtrann/ktq-skills
/plugin install ktq-skills@ktq-skills
```

The repo is private, so git on the machine must be logged in to GitHub.

Pull new skills later with `/plugin marketplace update ktq-skills`.

## Add a skill

1. Create `skills/<skill-name>/SKILL.md` (with `name` and `description` frontmatter) plus any files it needs.
2. Bump `version` in `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.
3. Commit and push.

## Skills

| Skill | Source | License |
|---|---|---|
| `diagram-design` | [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (trimmed) | MIT, see `skills/diagram-design/LICENSE` |
