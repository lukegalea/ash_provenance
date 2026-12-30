# Changelog

## Unreleased

- `AshProvenance.AgentRun.explain/3`: explains a value an agent run produced as run, mission (as the plan), verdict
  and evidence, with `not_recorded` gaps where the verdict or its evidence was not recorded.
- A run map may carry `open_world` (the run had read from outside the host; it marks the generation step and is
  exported as `ap:openWorld`) and `unsettled` (effects started with no settled outcome). A cut explanation is a
  `truncated` gap and an unsettled count is an `outcome_unknown` gap; `AshProvenance.Step` accepts the new
  `open_world` field and `AshProvenance.Gap` the `truncated` and `outcome_unknown` kinds.

## 0.1.0

- Address, EntityRef, Plan, Integrity, Step, Gap, MatchedRules and Explanation structs with validating constructors.
- PROV-O JSON-LD export (`AshProvenance.Export.ProvO`).
