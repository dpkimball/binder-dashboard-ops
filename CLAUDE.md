# CLAUDE.md

Guidance for agents working in `binder-dashboard-ops`.

## What this crate is

`repo-dashboard`-specific automation: hygiene findings-apply
(`HygieneEngine`/`HygieneWorkflow`) and documentation review
(`DocumentationReviewWorkflow`). Extracted from `binder-ai` (see
`binder-ai#73` / `binder-ai/docs/specs/scope-boundary-review.md`) because
this is dashboard-specific JSON contract and CLI adapters, not general AI
orchestration.

Depends on `binder-ai` as a library for `AiClient`, `Knowledge`/
`CodeintelKnowledge`/`ProcessCodeintelCli`, `Runtime`/`LocalRuntime`/
`MemoryRuntime`, `RoutingPolicy`, `WorkspaceLayout`, and `WorkflowError`. Do
not reimplement any of that here — depend on `binder-ai`'s public API.

Do not add routing, prompts, provider selection, or general orchestration
here — that's `binder-ai`'s job. This crate only owns the dashboard-shaped
contract (`SkillApplyDocument`, `SkillFindingJson`, `FindingKind`,
`DocumentationReviewRequest`) and the two CLI adapters that `repo-dashboard`
shells out to.

## Layout

```text
src/
  hygiene/         # HygieneEngine (deterministic + AI-assisted remediation),
                    HygieneWorkflow (discovery in, apply out), skill.rs
                    (Cursor hygiene skill JSON contract)
  documentation/    # DocumentationReviewWorkflow (inspect only, no edits)
  bin/
    hygiene_apply.rs         # repo-dashboard / Cursor skill adapter
    documentation_review.rs  # repo-dashboard adapter
```

## Build

```sh
cargo test
cargo clippy --all-targets -- -D warnings
cargo fmt -- --check
make b
```

## Consumer

`repo-dashboard`'s `Dockerfile` builds both binaries via `cargo install
--path . --bin hygiene_apply --bin documentation_review` and copies them into
its image. `repo_dashboard/hygiene.py` shells out to `hygiene_apply` on
`PATH`. `.cursor/skills/repo-dashboard-hygiene/SKILL.md` documents the JSON
contract these binaries speak.

## Logging

`tracing` metadata only, never file contents, prompts, or command
stdout/stderr with secrets — same rule as `binder-ai`.

## Publish

Private Kellnr (`CARGO_REGISTRY=dpk`). `env.sh` sets `PUBLISH_CRATE=true` for
local `make b`. No public binary distribution — internal tooling only.
