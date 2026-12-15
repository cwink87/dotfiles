# Agent Skills: condensed specification

Read this when you need exact constraints or a fast audit of an existing
skill. Source: the Agent Skills specification at agentskills.io.

## Directory

```text
skill-name/
├── SKILL.md          # required
├── scripts/          # optional: executable helpers
├── references/       # optional: detail loaded on demand
├── assets/           # optional: templates and static resources
└── ...               # any additional files
```

## Frontmatter

| Field | Required | Constraint |
| --- | --- | --- |
| `name` | Yes | 1-64 chars; lowercase letters and digits (unicode) plus `-`; no leading, trailing, or doubled hyphens; must equal the parent directory name |
| `description` | Yes | 1-1024 chars; non-empty; states what the skill does and when to use it |
| `license` | No | License name or a bundled license file |
| `compatibility` | No | 1-500 chars; environment requirements such as packages or network |
| `metadata` | No | Map of string keys to string values; use it for client extensions and bookkeeping |
| `allowed-tools` | No | Space-separated pre-approved tools; experimental |

The body after the frontmatter is free-form Markdown.

## Progressive disclosure

| Layer | Loaded | Budget |
| --- | --- | --- |
| `name` + `description` | At startup, for every skill | About 100 tokens |
| `SKILL.md` body | When the description matches | Under 500 lines, under about 5,000 tokens |
| `scripts/`, `references/`, `assets/` | On demand | As needed |

## Description guidance

- Say what it does, then when to use it.
- Include the words a user would actually type: artifact names, file types,
  task verbs.
- Prefer specifics over categories: "review a Go diff for nil dereferences"
  beats "help with code".
- Keep it to a sentence or two. The 1024 limit is a ceiling, not a target.

## File references

- Use paths relative to the skill root.
- Keep them one level deep: `references/api-errors.md`, not
  `references/go/errors/api.md`.
- Say when to read a file, for example: "Read `references/schema.md` if the
  response is not JSON."

## Validation commands

```bash
# Bundled validator, run from this skill's directory
scripts/validate_skill.py ./my-skill

# Reference validator from the Agent Skills project, if installed
skills-ref validate ./my-skill
```

Consumer-specific check, Crush. The program must live under the module path
(`github.com/charmbracelet/crush/...`) because `internal/` imports are
restricted:

```go
s, err := skills.Parse("path/to/my-skill/SKILL.md")
if err != nil { /* frontmatter did not parse */ }
if err := s.Validate(); err != nil { /* spec violation */ }
```

## Audit checklist for an existing skill

- [ ] `SKILL.md` exists and starts with YAML frontmatter.
- [ ] `name` matches the directory and passes the character rules.
- [ ] `description` is present, under 1024 characters, and states when to use
      the skill.
- [ ] Frontmatter parses with the consumer's parser, not just by eye.
- [ ] `SKILL.md` is under 500 lines and has no duplicated reference material.
- [ ] Every bundled file is referenced with a condition for loading it.
- [ ] Relative links resolve; no reference is more than one level deep.
- [ ] Code fences balance and tables have consistent columns.
- [ ] The procedure matches a real run and includes a validation step.
- [ ] The self-check items can fail.
- [ ] No secrets, personal paths, or placeholders in the instructions.
