//! repo-dashboard hygiene and documentation-review automation.
//!
//! Extracted from `binder-ai` (see `binder-ai#73` /
//! `binder-ai/docs/specs/scope-boundary-review.md`). This crate owns the
//! `repo-dashboard`-specific JSON contracts and CLI adapters; general AI
//! orchestration (`AiClient`, `Knowledge`, `Runtime`, routing, prompts)
//! stays in `binder-ai`, which this crate depends on as a library.

mod documentation;
mod hygiene;

pub use documentation::{
    DocumentationGap, DocumentationReviewReport, DocumentationReviewRequest,
    DocumentationReviewWorkflow,
};
pub use hygiene::{
    dispatch, AutoRemediation, DeterministicAction, DispatchDecision, Finding, FindingKind,
    FindingOutcome, HygieneConfig, HygieneEngine, HygieneReport, HygieneWorkflow,
    HygieneWorkflowReport, HygieneWorkflowRequest, OperationalContext, ProjectKind,
    RemediationType, Severity, SkillApplyDocument, SkillApplyReport, SkillFindingJson,
    SkillOperationalJson, SkillOutcomeJson,
};
