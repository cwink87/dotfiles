---
# Delete this frontmatter if the repository's docs do not use it.
title: "PRD NNNN: <Title>"
summary: <One line a reader can repeat.>
description: <What this PRD specifies and why it exists, one or two sentences.>
tags: prd, <area>
---

# PRD NNNN: <Title>

| Field | Value |
| --- | --- |
| Status | Draft |
| Created | <YYYY-MM-DD> |
| Owner | <Person or team> |
| Stakeholders | <Who reviews or is affected> |
| Depends on | <Relative PRD links, or Nothing> |
| Blocks | <Relative PRD links, or Nothing> |

## Step 1: Crystallize the problem

### Description

<Two or three sentences. No jargon, no solution.>

### Problem

**<One sentence: what goes wrong, for whom, and why it matters. No solution.>**

Explicitly not solving here:

- <Adjacent problem this PRD does not take on>
- <Another boundary>

### Why: evidence this is a real problem

**1. <Claim.>**

<Citation: `path/to/file:42`, or a command and its exact output.>

**2. <Claim.>**

<Citation or reproduction.>

**3. <Claim.>**

<Citation or reproduction.>

Qualitative evidence:

- <What people reported, what broke, what was tried before.>

Playing devil's advocate:

- *"<Strongest objection.>"* <Answer, or an honest concession.>

### Success: how we know the problem is solved

| # | Metric | Target | How measured |
| --- | --- | --- | --- |
| M1 | <Observable metric> | <Number or state> | <Test, CI job, command, or audit> |
| M2 | <Observable metric> | <Number or state> | <How> |

<State which metrics are machine-checked and which are judgement calls. Name
the one metric that would tell you the project failed.>

### Audience

- **<Group>**: <What they get, what they pay.>
- **<Group>**: <...>

### What: what this looks like

<End state in a short list, table, or diagram. Files added or changed. One
sentence naming the boundary.>

## Step 2: Align on the problem

### Review

| Reviewer | Area | Status |
| --- | --- | --- |
| <Who> | <What they judge> | Pending |

### Open questions

| # | Question | Decision | Rationale |
| --- | --- | --- | --- |
| Q1 | <Question> | <Recommended answer> | <Why, with evidence> |

### Alignment log

| Date | Change | Source |
| --- | --- | --- |
| <YYYY-MM-DD> | Initial draft | <Audit, review, or issue> |

## Step 3: Keep coming back to the problem

<Name the failure mode this PRD prevents.>

Checkpoints:

- **Design review.** <What to restate before discussing solutions.>
- **PR review.** <What every change must show.>
- **<Periodic audit>.** <Who, how often, what they check.>

Re-validation triggers, meaning reopen this PRD:

- <Event>
- <Event>

## Specification

### 1. <Change>

<What changes, where, and why. Show exact config, code, or command blocks for
anything fragile.>

### 2. <Change>

<...>

## Acceptance criteria

- [ ] <Observable outcome.>
- [ ] <Observable outcome.>
- [ ] <Verification that fails when the change is wrong.>

## Risks and edge cases

| Risk | Likelihood | Mitigation |
| --- | --- | --- |
| <Risk> | <Low/Medium/High> | <What reduces or accepts it> |

## Verification

```bash
<command>    # <expected result>
<command>    # <expected result>
```

## References

All line references are against commit `<sha>`.

- `<path:line>`: <what it shows.>
- `<path:line>`: <what it shows.>
- <Related PRD links.>
