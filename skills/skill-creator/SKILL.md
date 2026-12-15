---
name: skill-creator
description: "Create, update, or audit an Agent Skill, a folder with a SKILL.md that teaches an agent a procedure. Use when asked to create a skill, write or edit a SKILL.md, package a workflow for agents, turn a completed task into a reusable skill, or check an existing skill against the Agent Skills specification. Covers scoping, progressive disclosure, frontmatter rules, bundled files, and validation with the consuming agent."
user-invocable: true
metadata:
  version: "1.0"
---

# Skill Creator

A skill is procedural knowledge an agent loads on demand. Its description is
the trigger; its body is the procedure. A skill that never activates is dead
weight, and a skill that activates on everything is noise.

Build skills from work that already happened. Do not invent procedures from
memory.

## When to use

- The user asks for a skill, a `SKILL.md`, or to package a workflow for an
  agent.
- A task was just completed that will recur, and the steps, corrections, and
  formats are worth keeping.
- An existing skill needs review: vague description, bloated body, broken
  frontmatter, or untested activation.

Do not use for agent configuration that is not a skill (prompts, hooks, MCP
servers), or for one-off instructions the user will never repeat.

## Non-negotiable rules

1. **Extract from a real task.** Use the conversation or a completed run.
   Record what worked, what the user corrected, and what format the output
   took. Generic best-practice text is not a skill.
2. **The description decides everything.** The name and description are all
   that load at startup. The description must say what the skill does, when to
   use it, and the words a user would actually say.
3. **Keep the always-loaded core small.** `SKILL.md` should stay under 500
   lines and roughly 5,000 tokens. Move detail into `references/`, templates
   into `assets/`, and executable helpers into `scripts/`. Tell the agent when
   to load each one.
4. **Validate with the consumer.** Parse the skill with the agent that will
   load it, or with a reference validator. Reading it carefully is not
   validation.
5. **Stay portable.** Use the standard frontmatter fields. Client-specific
   fields are allowed but must not be required for the skill to work.

## Step 0: Mine a real workflow

Before writing, answer these from evidence:

- **What was the task?** One sentence.
- **What steps actually worked?** The sequence, including commands and file
  paths.
- **What went wrong and had to be corrected?** Every correction is a rule or a
  gotcha.
- **What were the inputs and outputs?** File shapes, frontmatter, formats.
- **What did the project already know?** Conventions, paths, tooling.
- **What would an agent get wrong without this?** Keep only that.

Delete anything the agent already knows. A skill that explains what a file is
or how HTTP works wastes context.

## Step 1: Scope and name it

One coherent unit of work. Too narrow and several skills must load for one
task; too broad and the description cannot trigger precisely.

- Write the one-sentence purpose.
- Write the "do not use for" boundary.
- Choose a name: lowercase letters, digits, and hyphens; at most 64
  characters; no leading, trailing, or doubled hyphens; identical to the
  directory name; descriptive of the task, not the team.
- List five prompts that should load the skill and three that should not. If
  the description cannot separate them, rescope.
- Place the folder in a directory the client scans. For Crush, that includes
  `~/.agents/skills` globally and `.agents/skills` in the project. Other
  clients use equivalent global and project-local locations.

## Step 2: Write the frontmatter

| Field | Required | Constraint |
| --- | --- | --- |
| `name` | Yes | Max 64 chars, lowercase alphanumeric and hyphens, matches directory |
| `description` | Yes | Max 1024 chars, non-empty, what plus when |
| `license` | No | License name or bundled file |
| `compatibility` | No | Max 500 chars, environment requirements |
| `metadata` | No | Map of string keys to string values |
| `allowed-tools` | No | Space-separated pre-approved tools (experimental) |

Rules that prevent real failures:

- **Quote any description containing a colon.** An unquoted `Use when: ...`
  is invalid YAML, so the skill will not load.
- Keep the description on one line unless you have verified the consumer
  parses folded YAML.
- Put client extensions at the top level only if the target client documents
  them (for example, Crush's `user-invocable: true`), and never rely on them
  for the core procedure.
- Put your own bookkeeping under `metadata`, with string values.

## Step 3: Write `SKILL.md`

Recommended order:

1. Title and a two-sentence purpose.
2. **When to use**, including the negative case.
3. **Rules** that are not negotiable, each with the reason.
4. **Procedure**, numbered, in the order the work happens.
5. **Self-check** as `- [ ]` items that can fail.
6. **Gotchas** drawn from real failures.
7. **Bundled files**, each with when to read or run it.

Writing rules:

- **Defaults, not menus.** Recommend one approach. Mention alternatives only
  when the tradeoff is real, and say when to pick each.
- **Procedures over declarations.** "Run X, then check Y" beats "X is
  important".
- **Match specificity to fragility.** Exact commands for fragile steps; goals
  and rationale for steps with several valid paths.
- **Explain why for flexible parts.** An agent that understands the purpose
  makes better context-dependent choices.
- **Include a validation loop.** Show the command or check that proves the
  work is correct, and what failure looks like.
- **Do not narrate the obvious.** Skip definitions, history, and tool
  tutorials.

## Step 4: Bundle supporting files

- `assets/`: templates and static resources. A template is better than a long
  description of a format.
- `references/`: detail loaded on demand. Keep each file focused and one level
  deep from the skill root. Say exactly when to read it, not "see references".
- `scripts/`: helpers the agent can run. Self-contained, standard library
  where possible, helpful errors, non-zero exit on failure.

Every bundled file needs a line in `SKILL.md` explaining when to use it.

## Step 5: Validate

1. Run the bundled validator from this skill's directory:
   `scripts/validate_skill.py <skill-dir>`.
2. Parse the skill with the consuming agent. In Crush, `internal/skills`
   exposes `Parse` and `Validate`; a temporary Go program can call both, as
   long as it lives under the module path so `internal/` imports are allowed.
   The Agent Skills project ships `skills-ref validate` for the same purpose.
3. Run the trigger test from Step 1: the five prompts must match the
   description; the three negatives must not.
4. Start a fresh session and confirm the skill appears and activates. Many
   clients discover skills at startup, so restart before trusting activation.
5. If the skill was used on a task, read the trace, not just the output. Cut
   steps the agent ignored and clarify steps it fumbled.

## Updating an existing skill

- Read the current `SKILL.md` and every bundled file before editing.
- Keep the directory name and `name` in sync; renaming one requires renaming
  both.
- Change the procedure, not just the prose. If behavior changes, bump
  `metadata.version`.
- If the skill no longer matches its description, fix the description first:
  the trigger is the contract.
- Re-run the validator, the consumer parser, and the trigger test.

## Self-check before delivering

- [ ] Name matches the directory and passes the character rules.
- [ ] Description is under 1024 characters, quotes any colon, and states what
      and when.
- [ ] The five positive prompts match the description; the three negatives do
      not.
- [ ] `SKILL.md` is under 500 lines; detail lives in bundled files.
- [ ] Every bundled file is mentioned with a condition for loading it.
- [ ] Frontmatter parses as YAML and passes the consumer's validator.
- [ ] Relative links resolve and are one level deep.
- [ ] Code fences balance; tables have consistent columns.
- [ ] No placeholders, secrets, personal paths, or machine-specific versions
      in the instructions. Templates may contain placeholders.
- [ ] The procedure was extracted from a real run, not invented.
- [ ] The self-check items can actually fail.

## Gotchas

- **Unquoted colons break the frontmatter.** This is a common failure that is
  easy to miss. Quote the description.
- **Name and directory must match.** Renaming the folder without the
  frontmatter (or the reverse) makes the skill undiscoverable.
- **A vague description never triggers.** "Helps with documents" matches
  nothing. Name the task, the artifact, and the words users say.
- **Everything in `SKILL.md` crowds out the work.** Move detail out and say
  when to load it.
- **Deep reference chains do not get read.** Keep references one level from
  the skill root.
- **Copying a skill without its assets.** Templates and scripts are part of
  the procedure.
- **Testing only the happy path.** Validate the negative prompts too; a skill
  that activates on everything is worse than none.
- **Assuming client extensions are portable.** Keep them optional and
  documented.
- **Leaving placeholders in a shipped skill.** Placeholders belong in
  templates, not in the instructions.

## Bundled files

- `assets/SKILL.template.md`: copy this skeleton for a new skill.
- `references/spec-checklist.md`: the condensed specification and validation
  commands, for when you need exact constraints.
- `references/worked-example.md`: read when you want a model of the extraction,
  including the defects validation caught in `prd-writer`.
- `scripts/validate_skill.py`: run before delivering; checks frontmatter,
  naming, structure, links, and fence balance.
