defmodule AshProvenance.AgentRunAttackTest do
  use ExUnit.Case, async: true

  alias AshProvenance.{Address, AgentRun, Explanation, Fixtures}

  @base Fixtures.base()

  defp subject, do: Address.new!(base: @base, type: "release_note", id: "rn-4", attribute: "body")
  defp atom(id), do: Address.new!(base: @base, type: "acceptance_atom", id: id)

  defp run(overrides \\ %{}) do
    Map.merge(
      %{
        id: "run-42",
        agent: "release writer",
        mission: %{goal_item: "release-notes", goal_version: 3},
        approved_by: "release manager",
        verdict: %{"verdict" => "met", "criteria" => [%{"id" => "AC-1", "verdict" => "met"}]},
        evidence: [atom("a-1")]
      },
      overrides
    )
  end

  defp safe(overrides), do: AgentRun.explain(subject(), run(overrides))

  test "malformed criteria are an error or a gap, never a crash" do
    for criteria <- ["met", %{"a" => 1}, 7, [1, nil, "x"]] do
      assert match?({:ok, %Explanation{}}, safe(%{verdict: %{"verdict" => "met", "criteria" => criteria}})) or
               match?({:error, _}, safe(%{verdict: %{"verdict" => "met", "criteria" => criteria}}))
    end
  end

  test "criterion verdicts that are not short tokens are shown as unknown, not echoed" do
    secret = "the customer said: " <> String.duplicate("x", 400)
    {:ok, e} = safe(%{verdict: %{"verdict" => "met", "criteria" => [%{"verdict" => secret}, %{"verdict" => :met}]}})
    verdict_step = Enum.find(e.steps, &(&1.value != nil))
    assert verdict_step.summary == "2 criteria: 2 unknown"
  end

  test "a verdict that is not a short token is a gap, never shown" do
    {:ok, e} = safe(%{verdict: %{"verdict" => String.duplicate("long verdict text ", 30)}})
    assert [%{kind: :not_recorded}] = e.gaps
    refute Enum.any?(e.steps, &(&1.value != nil))
  end

  test "max_steps smaller than the head cuts honestly and never exceeds the bound" do
    for max <- [0, 1, 2, 3, 4] do
      {:ok, e} = AgentRun.explain(subject(), run(), max_steps: max)
      assert e.bounds.step_count <= max
      assert length(e.steps) <= max
      assert e.bounds.cut?
    end
  end

  test "a bad max_steps is an error, not a crash" do
    for bad <- [-1, "x", 1.5, nil] do
      assert {:error, {:invalid, :max_steps}} = AgentRun.explain(subject(), run(), max_steps: bad)
    end
  end

  test "a non-label approver is an error, not silently dropped" do
    assert {:error, {:invalid, :approved_by}} = safe(%{approved_by: :boss})
  end

  test "odd ids are an error or an explanation, never a crash" do
    for id <- ["", " ", "a/b", "é", String.duplicate("i", 500)] do
      r = AgentRun.explain(subject(), run(%{id: id}))
      assert match?({:ok, _}, r) or match?({:error, _}, r)
    end
  end

  test "extra run fields (tool calls, inputs, outputs) never reach the explanation" do
    {:ok, e} =
      safe(%{
        tool_calls: [%{name: "send", args: %{"secret" => "TOPSECRET"}}],
        input: "TOPSECRET prompt",
        output: "TOPSECRET output",
        verdict: %{
          "verdict" => "met",
          "reason" => "TOPSECRET",
          "criteria" => [%{"verdict" => "met", "reason" => "TOPSECRET"}]
        }
      })

    refute inspect(e) =~ "TOPSECRET"
  end

  test "a missing mission key is not the same as no mission: it is a gap" do
    {:ok, e} = AgentRun.explain(subject(), Map.delete(run(), :mission))
    assert Enum.any?(e.gaps, &(&1.kind == :not_recorded))
  end

  test "an atom verdict is never shown as a pass" do
    {:ok, e} = safe(%{verdict: %{verdict: :met}})
    refute Enum.any?(e.steps, &(&1.value != nil))
    assert [%{kind: :not_recorded}] = e.gaps
  end

  test "unknown and insufficient verdicts are shown as such" do
    for v <- ["unknown", "insufficient", "not_met"] do
      {:ok, e} = safe(%{verdict: %{"verdict" => v}})
      assert Enum.any?(e.steps, &(&1.value == {:value, v}))
    end
  end
end
