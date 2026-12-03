# binder-dashboard-ops

[![CI](https://github.com/dpkimball/binder-dashboard-ops/actions/workflows/ci.yml/badge.svg)](https://github.com/dpkimball/binder-dashboard-ops/actions/workflows/ci.yml)

`repo-dashboard`-specific automation: hygiene findings-apply and
documentation review, extracted from
[`binder-ai`](https://github.com/dpkimball/binder-ai) (see
[`binder-ai#73`](https://github.com/dpkimball/binder-ai/issues/73) /
[`docs/specs/scope-boundary-review.md`](https://github.com/dpkimball/binder-ai/blob/master/docs/specs/scope-boundary-review.md)
in that repo).

This crate is internal tooling — it ships binaries for use inside
`repo-dashboard`, not as a general-purpose CLI.

## Role

- `HygieneEngine` / `HygieneWorkflow` — apply deterministic and AI-assisted
  remediation to hygiene findings discovered by `repo-dashboard`. Findings
  come from live discovery; `binder-ai`'s `Knowledge` (bindb) is queried only
  when judgment needs an inspection set. Routine hygiene (fmt, clippy
  `--fix`, badge, delete merged branch) does not invoke a model.
- `DocumentationReviewWorkflow` — inspect README/docs findings; never edits,
  never calls a model.
- `hygiene_apply` — the Cursor skill / `repo-dashboard` apply adapter.
  Consumes the JSON contract in `src/hygiene/skill.rs`
  (`SkillApplyDocument`/`SkillFindingJson`).
- `documentation_review` — the `repo-dashboard` adapter for documentation
  findings.

Depends on [`binder-ai`](https://github.com/dpkimball/binder-ai) for
`AiClient`, `Knowledge`, `Runtime`, `RoutingPolicy`, and `WorkspaceLayout`.

## Usage

```bash
hygiene_apply --repo <dir> --store <bindb-store> --name <label> --input findings.json
documentation_review --repo <dir> --store <bindb-store> --name <label>
```

See `.cursor/skills/repo-dashboard-hygiene/SKILL.md` in `binder-workspace`
for the full findings JSON contract these binaries consume.

## Develop

Sibling checkout with shared build tooling (optional):

```text
workspace/
  dpk-build/   # or any BUILD_ROOT that provides Makefile.common
  binder-ai/
  binder-dashboard-ops/
```

```sh
cargo test
cargo clippy --all-targets -- -D warnings
make b   # lint + test; publishes to private Kellnr when configured
```

## Private Cargo registry (Kellnr)

Publishes to the org Kellnr registry `dpk`, not crates.io — same as
`bindb`/`binder-llm`/`binder-ai`.

```bash
make b   # lint, test, build, publish to DEV Kellnr
```

Do not set Cargo `[registry] default`. Token: `CARGO_REGISTRIES_DPK_TOKEN`.

## Consumers

| Crate/service | Role |
|---|---|
| `repo-dashboard` | Builds `hygiene_apply`/`documentation_review` into its Docker image; `repo_dashboard/hygiene.py` shells out to `hygiene_apply` on `PATH` |
| `.cursor/skills/repo-dashboard-hygiene` | Documents the JSON contract `hygiene_apply` consumes |
