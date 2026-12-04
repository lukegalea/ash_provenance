# Changelog

## Unreleased

- `AshProvenance.AgentRun.explain/3`: explains a value an agent run produced as run, mission (as the plan), verdict
  and evidence, with `not_recorded` gaps where the verdict or its evidence was not recorded.

## 0.1.0

- Address, EntityRef, Plan, Integrity, Step, Gap, MatchedRules and Explanation structs with validating constructors.
- PROV-O JSON-LD export (`AshProvenance.Export.ProvO`).
