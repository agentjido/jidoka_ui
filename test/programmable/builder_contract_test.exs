defmodule Jidoka.UI.BuilderContractTest do
  use ExUnit.Case, async: true

  alias Jidoka.UI.{Builder, Error}
  alias Jidoka.UI.Builder.State

  test "the Builder input schemas retain defaults and reject malformed input" do
    start = %{application_id: "app", goal: "Show the task", catalog: "basic/v1"}

    assert Zoi.parse(Builder.start_schema(), start) ==
             {:ok, Map.merge(start, %{source: %{}, source_state_revision: nil})}

    assert {:error, _} =
             Zoi.parse(Builder.start_schema(), Map.put(start, :source_state_revision, -1))

    assert {:error, _} = Zoi.parse(Builder.propose_schema(), %{candidate: nil})
    assert Zoi.parse(Builder.freeze_schema(), %{}) == {:ok, %{metadata: %{}}}
    assert Zoi.parse(Builder.activate_schema(), %{}) == {:ok, %{release_id: nil}}
    assert {:error, _} = Zoi.parse(Builder.activate_schema(), %{release_id: ""})
  end

  test "an idle Builder cannot propose, freeze, or activate an unknown release" do
    context = %{agent_state: Zoi.parse!(State.schema(), %{})}

    assert {:error, %Error{code: :invalid_builder_transition, details: %{status: "idle"}}} =
             Builder.record_draft(%{}, context)

    assert {:error, %Error{code: :invalid_builder_transition, details: %{allowed: ["valid"]}}} =
             Builder.freeze_release(%{}, context)

    assert {:error, %Error{code: :unknown_release, details: %{release_id: "missing"}}} =
             Builder.activate_release(%{release_id: "missing"}, context)
  end

  test "an unknown catalog stops a build before the first transition" do
    id = "unregistered/v1"
    start = %{application_id: "app", goal: "Show the task", catalog: id}
    input = Zoi.parse!(Builder.start_schema(), start)
    context = %{agent_state: Zoi.parse!(State.schema(), %{}), signal: %{id: "build-1"}}

    assert {:error, %Error{code: :unknown_catalog}} = Builder.resolve_catalog(id, context)

    assert {:error, %Error{code: :unknown_catalog, details: %{catalog: ^id}}} =
             Builder.begin_build(input, context)
  end
end
