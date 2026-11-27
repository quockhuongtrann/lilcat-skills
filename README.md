# lilcat-skills

Personal Claude Code plugin that bundles my skills.

## Install (Claude Code)

```
/plugin marketplace add quockhuongtrann/lilcat-skills
/plugin install lilcat-skills@lilcat-skills
```

The repo is private, so git on the machine must be logged in to GitHub.

Pull new skills later with `/plugin marketplace update lilcat-skills`.

## Add a skill

1. Create `skills/<skill-name>/SKILL.md` (with `name` and `description` frontmatter) plus any files it needs.
2. Bump `version` in `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.
3. Commit and push.

## Skills

| Skill | Source | License |
|---|---|---|
| `diagram-design` | [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (trimmed) | MIT, see `skills/diagram-design/LICENSE` |
| `minigraphify` | [quockhuongtrann/minigraphify](https://github.com/quockhuongtrann/minigraphify) (install the CLI with `uv tool install git+https://github.com/quockhuongtrann/minigraphify`) | MIT |
