---
name: prd-writer
description: "Write, review, or revise a PRD (product requirements document) that starts from a verified problem statement. Use when asked for a PRD, product spec, requirements doc, problem statement, or design proposal, or when a feature request is ambiguous and needs problem framing, success metrics, stakeholder alignment, acceptance criteria, and a validated implementation spec. Applies a three-step framework: crystallize the problem, align on it, and keep returning to it."
user-invocable: true
metadata:
  version: "1.0"
---

# PRD Writer

A PRD is a decision document, not a plan. It exists to make a problem
undeniable, a solution reviewable, and success measurable. The problem
statement is the product; everything else follows from it.

## When to use

- The user asks for a PRD, product spec, requirements document, problem
  statement, or design proposal.
- A feature request is ambiguous, has several plausible interpretations, or
  keeps growing while being discussed.
- Work spans multiple files, services, or teams and needs an agreed definition
  of done before implementation.

Do not use for bug reports, task lists, or ADRs; those are not problem
documents. A small change can still warrant a PRD when the problem is
ambiguous or the blast radius is large.

## Non-negotiable rules

1. **No solution before the problem.** The problem statement contains no
   proposed mechanism and no fix. Naming the existing system you are
   diagnosing is fine; naming the change is not. If the fix appears, rewrite
   it as a need.
2. **Every claim is verified and cited.** Cite `path:line` or a command's exact
   output. Record the commit that line numbers were read at.
3. **Every success metric is measurable.** At least one must be
   machine-checkable, not a matter of opinion.
4. **Each PRD can land green.** Do not put an invariant in a PRD that cannot
   pass until a later PRD ships; move it to the later one.
5. **The PRD is honest about what was not verified.** Mark it, do not smooth
   over it.

## Step 0: Gather ground truth

Do this before writing a single section. Most PRD failures are invented facts.

1. Find the surfaces the problem touches: code, config, CI, scripts, docs,
   schemas, tests. Read the actual files.
2. Run the commands the PRD will reference. Keep exact output, including error
   messages, versions, and exit behavior.
3. Record the commit: `git rev-parse --short HEAD`. State it once, near the
   references, as the anchor for every line number.
4. Search for prior attempts: existing `docs/`, plan directories, issues, ADRs,
   TODO comments, abandoned branches. An unshipped plan is evidence that the
   problem is real; it is not a specification and its numbers may be stale.
5. Distinguish three states: what the repo **declares**, what the machine
   **happens to have**, and what **nothing provides**. The third is usually the
   problem.
6. Validate the artifacts the PRD will specify with the tools that consume
   them: parse the config, resolve the pin, run the command. A specification
   that cannot be parsed is a specification that will not ship.
7. List what you could not verify and why. Put it in Risks or mark it inline.

If there is no codebase yet, ground truth is the user's context, existing
research, and prior art; say explicitly that no repository evidence exists.

If the evidence contradicts the request, say so in the PRD. A PRD that
dissolves a bad request is a success.

## Step 1: Crystallize the problem

Write these sections in this order. Do not skip ahead to the solution.

### Description

Two or three sentences: what this is about, in plain language, for a reader
who has never seen the codebase.

### Problem

One sentence. Test it against all five:

- Short enough to say in one breath.
- Focused on a single problem one owner can solve.
- Names a need that is currently unmet, not a missing feature.
- Contains both what goes wrong and why it matters.
- Contains no proposed fix, no chosen tool, and no implementation detail.

Then add a short "explicitly not solving here" list. Naming the boundary is
part of the problem statement, not an afterthought.

### Why: evidence this is a real problem

Three to five strong items, each one of:

- A reproducible command and its output.
- A `path:line` citation showing contradictory or missing declarations.
- A concrete observed failure with the message quoted exactly.
- A count derived by you, not copied from another document.

Then play devil's advocate: state the strongest case that this is not worth
solving, and answer it. If you cannot answer it, the PRD should say so.

### Success: how we know the problem is solved

A table with `Metric`, `Target`, and `How measured`. Rules:

- The measurement must be runnable or observable by someone else.
- At least one metric is asserted by a test, a CI job, or a check.
- Prefer counts and rates over adjectives. Never "works well" or "improved".
- Include the one metric that would tell you the project failed.

### Audience

Who benefits, and who pays the cost. Be specific: new contributors, existing
maintainers, CI, release engineering, agents reading the docs. "Everyone" is
not an audience.

### What: what this looks like

The end state at a glance: files added or changed, a small diagram, one
sentence describing the boundary. High level only; details belong in the
specification.

## Step 2: Align on the problem

- **Review** table: reviewer, area of concern, status.
- **Open questions** table: question, decision, rationale. Give a default
  recommendation for every question; do not present a menu of equals.
- **Alignment log**: date, change, source. Update it when a decision is
  confirmed, naming who confirmed it.

Share the draft with everyone affected, integrate the feedback, and re-share
until the problem statement is agreed. When people disagree, resolve the
disagreement about the problem, not about the solution.

If a decision genuinely belongs to the user, ask a targeted question, batch at
most five, and record the answer in the log. Never leave a question that you
could answer by reading the code.

## Step 3: Keep coming back to the problem

State the failure mode this PRD prevents, then the checkpoints that catch it:

- Design review: restate the problem before discussing the solution.
- Progress updates: report the problem and the success metric, not just status.
- PR review: every new mechanism names its source of truth.
- New task/target/command: ask whether it adds an undeclared dependency.
- Periodic audit: who re-checks the numbers, and how often.
- Re-validation triggers: the concrete events that mean this PRD must be
  reopened rather than patched around.

## Specification

Only now describe the change.

- One subsection per file or component, in dependency order.
- Show code, config, or schema blocks for anything fragile or exact. Prose is
  not enough for a version pin, a file list, or a command.
- **Acceptance criteria** as `- [ ]` items. Each one is observable by someone
  who did not do the work.
- **Risks** table: risk, likelihood, mitigation. Include the risks you cannot
  eliminate, and say why they are acceptable.
- **Verification**: commands that actually run, in order, with expected
  results. Mark anything not executed as unverified.
- **References**: `path:line` citations plus the commit anchor.

## File conventions

- Use the repository's existing PRD location and numbering if it has one.
  Otherwise default to `docs/prd/NNNN-snake-case.md`, where `NNNN` is a
  four-digit, zero-padded number.
- If `docs/prd/` already exists, read the most recent PRD first and follow its
  section order, frontmatter, and heading style.
- Next number is the highest existing number plus one. Never renumber, never
  reuse a number, even for a withdrawn PRD.
- One problem per file. Split when the clauses have different owners, success
  metrics, or acceptance criteria. A shared cause can justify one PRD even
  when it breaks several things.
- When splitting, declare `Depends on` and `Blocks` in a header table and keep
  the graph acyclic. Land them in dependency order.
- GitHub Flavored Markdown: tables, `- [ ]` task lists, fenced code with a
  language, relative links between PRDs. Mermaid is fine where the host
  renders it.
- Frontmatter only if the repository's other docs use it. Match the existing
  house style; do not invent a new one.
- Keep `Status` honest: Draft until the problem is confirmed, Accepted when
  the decision is made, Superseded with a link when replaced.
- Keep the problem statement at the top of the file. Reviewers will re-read it.

## Self-check before delivering

Every item must pass. Fix, do not annotate. Re-run this list against the
delivered file, not just the draft.

- [ ] Problem is one sentence, contains no proposed solution, and names an
      unmet need.
- [ ] Every evidence item cites `path:line`, exact command output, or a named
      external source.
- [ ] Line references are anchored to a stated commit.
- [ ] Success metrics are measurable; at least one is machine-checked.
- [ ] Every acceptance criterion is observable by someone else.
- [ ] Verification commands were run, or are marked unverified.
- [ ] Numbers and versions were re-derived, not copied from other documents.
- [ ] Counts, versions, and dependency links agree across the whole PRD set.
- [ ] No PRD's acceptance depends on a later PRD to pass.
- [ ] Quoted output is exact, including warning and error text.
- [ ] Fences balance, table columns are consistent, relative links resolve.
- [ ] Nothing secret, personal, or machine-specific is included.

## Gotchas

- **Copied numbers drift.** A tool count, a version, or a line number from an
  earlier plan is a hypothesis. Re-derive it.
- **"Documented" is not "declared".** A command mentioned in prose may not be
  runnable; a tool named in a comment may not be installed. Check where it is
  actually referenced.
- **Abridged quotes mislead.** If you trim command output, say so or quote it
  whole.
- **Environment precedence surprises.** A tool manager or task runner may let
  an exported variable beat a file's setting. Verify the behavior, do not
  assume it.
- **A plan is not evidence of implementation.** Plans and drafts describe
  intent. Look for the tracked artifact.
- **A name is not availability.** A tool can be missing from the package
  manager's registry, a flag can be removed, a config key can be renamed.
  Verify resolution and parsing, not just the spelling.
- **Validate the artifact with its consumer.** Parse the config with the real
  parser, install the pin with the real installer, run the command with the
  real runner. Reading it carefully is not verification.
- **Tests that read two files are the cheapest drift guard.** When two files
  must agree, propose the test, not just the convention.
- **Solutions leak into success metrics.** "Adopt X" is a solution. "Zero
  manual steps from clone to green tests" is a metric.
- **Sequencing breaks green builds.** A test that must fail until the next PRD
  lands belongs in the next PRD.

## Bundled files

- `assets/prd-template.md`: copy this skeleton for a new PRD.
- `references/worked-example.md`: a condensed, annotated PRD showing the shape
  and the level of evidence expected.
