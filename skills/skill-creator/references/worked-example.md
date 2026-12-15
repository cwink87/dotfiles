# Worked example: from a completed task to a skill

This is how `prd-writer` was built, including the defects that validation
caught. Use it as the shape for extraction, not as content to copy.

## 1. The real task

The user asked for PRDs specifying how to add a toolchain manager to a Go
repository. That work produced four PRDs. The skill extraction then produced
`SKILL.md`, a template, and a worked example. The completed task, not a
generic article, was the source material.

What the run contained:

- A workflow: gather ground truth, crystallize, align, keep returning.
- Corrections the work needed, several prompted by the user's review: verify
  claims, don't invent versions, don't put a test in a PRD that cannot pass
  until a later one lands.
- Output formats: a frontmatter block, a metadata table, numbered steps, an
  acceptance checklist, a risks table, a references section with a commit
  anchor.
- Failure modes discovered while doing it: a quoted command that was abridged,
  a tool absent from the package registry, a config setting whose name we had
  guessed wrong, a test that could not run under the environment it inherited.

## 2. What became what

| Source material | Destination |
| --- | --- |
| The three-step workflow and its rules | `SKILL.md` body |
| The section order and field table | `assets/prd-template.md` |
| The constraint list and self-check | `SKILL.md` self-check and gotchas |
| A real PRD, condensed | `references/worked-example.md` |
| The provenance and corrections | this file |

Nothing was invented. The template was assembled from the PRDs that were
actually written; the gotchas were failures that actually occurred.

## 3. Scoping decisions

- **One coherent unit.** Writing and reviewing PRDs. Not project management,
  not roadmap planning, not issue triage.
- **Name.** `prd-writer`: lowercase, hyphenated, matches the directory, and
  describes the task.
- **Description.** Names the artifact (PRD, product spec, problem statement),
  the situations (ambiguous feature request, multi-team work), and the verbs a
  user would say. It does not describe the framework's history.
- **Boundary.** Explicitly excludes bug reports, task lists, and ADRs, because
  those are not problem documents.

## 4. What validation caught

These are the reasons the skill-creator insists on running a validator.

1. **Unquoted colon in the description.** `Applies a three-step framework:
   crystallize ...` is invalid YAML. The file failed a YAML parse and would
   fail the consumer's parser too, so it would never have loaded. Quoting the
   description fixed it.
2. **Rules that contradicted the example.** The draft said a problem statement
   may contain no tool name, but the example PRD named the Taskfile it was
   diagnosing. It also said "if it needs 'and', it is two PRDs", while the
   example was one PRD covering four tasks with a shared cause. Both rules
   were rewritten to match the work.
3. **A blanket exclusion that was wrong.** "Do not use for single-file
   changes" would have rejected a small change with a large blast radius.
4. **A dangling relative link.** The worked example linked to a sibling PRD
   that does not exist inside the skill folder. It became plain code text.
5. **Missing sections in the example.** The example lacked a stakeholders row
   and a verification block that the template required, which would have
   taught the wrong shape.
6. **An overstated portability claim.** "`~/.agents/skills` is the portable
   global convention" became "place the folder where the client scans, such
   as `~/.agents/skills` for Crush", because the specification does not
   mandate a global path.

## 5. Validation sequence that worked

```bash
# 1. Structure, naming, links, fences
~/.agents/skills/skill-creator/scripts/validate_skill.py \
  ~/.agents/skills/prd-writer

# 2. The consumer's parser and validator
#    (a temporary Go program calling skills.Parse and skills.Validate)

# 3. Trigger test
#    five prompts that should load it, three that should not

# 4. Fresh session
#    most clients discover skills at startup, so restart before trusting it
```

## 6. What was cut

- Definitions of what a PRD is and why problem statements matter. The agent
  knows.
- The framework's origin story and citations. Interesting to a human, not
  load-bearing for the procedure.
- A list of every possible PRD section. The template carries the required
  ones; optional sections belong to the repository's house style.
- General writing advice. It did not come from the run and would not change
  behavior.

## Takeaway

The skill is the residue of the task: the steps, the corrections, the formats,
and the failures. If a sentence would not have changed how the original work
was done, it does not belong in the skill.
