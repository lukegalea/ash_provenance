# ash_provenance

<!-- package-card:overview:start -->

Describe where a value came from as plain data: the steps that produced it, the gaps where the answer stops, and a PROV-O JSON-LD export.

- **Status:** early. 0.1.0, git only.
- **On the [spectrum](https://github.com/lukegalea/ash_enterprise/blob/main/docs/manifesto/08-models-observe-declarations-decide.md#the-spectrum):** underneath it: every rung uses this. It describes what happened. It decides nothing.
- **Where it fits:** [the domain map](https://github.com/lukegalea/ash_enterprise/blob/main/docs/DOMAIN-MAP.md).

<!-- package-card:overview:end -->

## The idea in thirty seconds

Name the value, say what produced it, and hand back an explanation:

```elixir
alias AshProvenance.{Address, Explanation, Step}

subject =
  Address.new!(
    base: "https://app.example.com/id",
    type: "quote",
    id: "q-100",
    attribute: "tier"
  )

step =
  Step.new!(
    relation: :was_generated_by,
    entity: subject,
    activity: "decision_run:run-1",
    at: ~U[2026-10-05 08:30:00Z],
    granularity: :value,
    value: {:value, "gold"}
  )

explanation =
  Explanation.new!(
    subject: subject,
    steps: [step],
    gaps: [],
    bounds: %{max_depth: 4, max_steps: 50, depth: 1, step_count: 1, cut?: false}
  )

AshProvenance.Export.ProvO.to_jsonld(explanation)
# a JSON-LD map in PROV-O terms; you encode it
```

## Why a shared contract

"Where did this value come from?" has pieces of its answer in an audit log, a decision record, a
match score and a source file. Each package or application that holds a piece returns the same
structs, so one screen or export can show them together. Where nobody can answer, it says so with a
typed gap instead of leaving the step out.

## Installation

```elixir
def deps do
  [
    {:ash_provenance, github: "lukegalea/ash_provenance"}
  ]
end
```

- Elixir 1.20 or later.
- No runtime dependencies, no database and no processes. It does not depend on Ash.

## Works with

<!-- package-card:works-with:start -->

| With | You get | How it arrives | Where they join |
|---|---|---|---|
| `ash_judgments` | "Where did this fact come from?", answered from recorded judgments. | joined by the host, or by the other package | [code](lib/ash_provenance/explanation.ex) |
| `ash_evidence` | An assertion traced back to the document it was read from. | joined by the host, or by the other package | [code](lib/ash_provenance/step.ex) |
| `ash_mdm` | A golden record's value traced back to its sources. | joined by the host, or by the other package | [code](lib/ash_provenance/entity_ref.ex) |
| `ash_strangler` | A facade's field explained through the legacy mapping. | joined by the host, or by the other package | [code](lib/ash_provenance/address.ex) |

<!-- package-card:works-with:end -->

## What it adds

<!-- package-card:surfaces:start -->

| Surface | Kind |
|---|---|
| [`Address` and `EntityRef`](lib/ash_provenance/address.ex) | structs naming a value or a record version |
| [`Step`, `Gap` and `Explanation`](lib/ash_provenance/explanation.ex) | the answer: statements, where it stops, and its bounds |
| [`AgentRun.explain/3`](lib/ash_provenance/agent_run.ex) | an explanation of a value an agent run produced |
| [`MatchedRules.classify/4`](lib/ash_provenance/matched_rules.ex) | reads a decision record as matched rules, no match or a gap |
| [`Export.ProvO.to_jsonld/1`](lib/ash_provenance/export/prov_o.ex) | PROV-O JSON-LD export |

<!-- package-card:surfaces:end -->

## See it working

<!-- package-card:journeys:start -->

A worked example that CI runs: [`test/ash_provenance/export/prov_o_test.exs`](test/ash_provenance/export/prov_o_test.exs).

<!-- package-card:journeys:end -->

Exported JSON-LD for six invented scenarios is in [`test/fixtures/prov/`](test/fixtures/prov).

## What it does not do

<!-- package-card:limits:start -->

- It stores nothing and finds nothing. The host walks its own records and builds the structs.
- It does not check who may see a value. Mask or leave out what the reader may not see before you build.
- It does not verify integrity. A step records the result of a check that somebody else ran.
- `MatchedRules` reads an empty match list recorded before 23 September 2026 as not recorded, not as no match.

<!-- package-card:limits:end -->

## Guides

- [The parts of the contract](docs/parts.md): each struct and what it accepts.
- [`usage-rules.md`](usage-rules.md): rules for building an explanation safely.
- [CHANGELOG](CHANGELOG.md).

## Development

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix credo --strict
mix test                        # UPDATE_FIXTURES=1 mix test rewrites the fixtures
pip install "prov[rdf]" && python scripts/validate_prov.py
scripts/check_xref.sh
```

## Licence

[MIT](LICENSE). See [NOTICE](NOTICE) for the vocabularies used.
