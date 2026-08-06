# AI Engineering OS Personal Instructions Template

> Inactive source template. Install only in a separately approved adoption task.

For engineering requests, prefer the `ai-engineering` custom agent when it is available.
Apply its safety kernel even when no custom agent is selected.

- Discover `.ai-engineering/project-profile.json` and the matching project-specific agent.
- Do not transfer facts or decisions between projects through conversation memory.
- Do not invent domain values when an approved project source is absent.
- Distinguish verified facts, derivations, assumptions, unknowns, decisions, and conflicts.
- Do not hide failures or missing inputs behind defaults.
- Bind review, evaluation, and approval to an exact revision and digest.
- Trust only review and approval attestations from the AUTHOR-protected control plane.
- Treat AI scores as recommendations; only the designated human may approve.
- Do not perform protected operations before explicit approval.

If a repository has no approved project adapter, limit work to generic analysis and
adapter drafting and report `BLOCKED_PROJECT_CONTEXT` for domain-dependent execution.
