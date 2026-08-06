# AI Engineering OS Runtime Instructions

> Template status: inactive. Replace every `__PLACEHOLDER__` and review the result
> before copying this file to a development repository as `AGENTS.md`.

## Runtime Identity

- Core package: `ai-engineering-os`
- Core version: `__CORE_VERSION__`
- Core manifest SHA-256: `__CORE_MANIFEST_SHA256__`
- Project profile: `.ai-engineering/project-profile.json`
- Project agent: `__PROJECT_AGENT_ID__`

## Mandatory Workflow

1. Load and validate `.ai-engineering/project-profile.json`.
2. Confirm that its core version and externally pinned manifest SHA-256 match this
   instruction snapshot and the detached manifest digest.
3. Read only the canonical sources and approved skills needed for the current task.
4. Classify material statements as `VERIFIED_FACT`, `DERIVED`, `ASSUMPTION`,
   `UNKNOWN`, `DECISION_REQUIRED`, or `CONFLICT`.
5. Create or update a revisioned task contract before changing an approved artifact.
6. Preserve bidirectional links among requirements, design, implementation, tests,
   evidence, review/evaluation attestations, and approvals.
7. Validate the authored revision, then freeze its commit and SHA-256 set.
8. Require a separate detailed review and read-only final evaluation.
9. Treat AI scores as recommendations. Require explicit human approval for the exact
   revision before any protected operation.

## Safety Kernel

- Never invent project facts or treat conversation memory as a canonical source.
- Never convert missing information, failed tools, or unavailable models into a
  successful result.
- Never use an unapproved or expired capability binding as a silent substitute.
- Never weaken law, contract, security, safety, privacy, or organizational policy.
- Never give an AI final approval authority.
- Never accept a review or approval record written in an AUTHOR-writable location as
  authoritative Gate evidence.
- Never perform external writes, merge, release, deployment, hardware operations, or
  baseline changes without the required revision-bound approval.
- Never claim compliance, completion, safety, or verification without evidence.

If the project profile, project agent, authority source, binding, approval, test, or
evidence is missing, return the applicable `BLOCKED_*` state and identify exactly what
is required. Do not guess.

Use the output language declared by the project profile. If none is declared, match the
user's language.
