defmodule Jidoka.UI.FlowBuilderTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI.FlowBuilder
  alias Jidoka.UI.FlowBuilder.Graph
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp graph do
    Graph.new!("draft", [
      %{id: "a", kind: "step", label: "Source"},
      %{id: "b", kind: "map", label: "Check", data: "a"},
      %{id: "c", kind: "choice", label: "Decide", data: "b", needs: ["a"]}
    ])
  end

  defp edit(graph, op, fields) do
    event = Map.merge(%{"board" => graph.id, "revision" => graph.revision, "op" => op}, fields)
    Graph.change(graph, event)
  end

  defp change(graph, op, fields) do
    assert {:ok, next} = edit(graph, op, fields)
    assert next.revision == graph.revision + 1
    next
  end

  test "a board uses the Easel hook, native ports and an inspector with unique IDs" do
    assigns = %{graph: graph(), other: Graph.new!("second", [])}

    html =
      rendered_to_string(~H"""
      <FlowBuilder.board graph={@graph} on_change="edit" class="custom" data-test="one" />
      <FlowBuilder.board graph={@other} on_change="edit" />
      """)

    assert html =~ ~s(id="draft-links-340")
    assert html =~ ~s(id="second-links-340")
    assert html =~ ~s(phx-hook="Easel.LiveView.Easel")
    assert html =~ "bezierCurveTo"
    assert html =~ "setLineDash"
    assert html =~ ~s(aria-label="Result · Source")
    assert html =~ ~s(aria-label="Needs · Decide")
    assert html =~ ~s(id="draft-edit-a-label")
    assert html =~ ~s(data-test="one")
    assert html =~ "Choose a type and add the first step."
  end

  test "moves change only the layout and selection and stay inside the board" do
    original = graph()
    moved = change(original, "move", %{"node" => "b", "x" => -5, "y" => 999})
    assert moved.layout["b"] == %{x: 20, y: 220}
    assert original.nodes == moved.nodes
    assert moved.selected == "b"
    assert {:error, _} = edit(moved, "select", %{"node" => "a", "revision" => 0})
    assert {:error, _} = edit(moved, "remove", %{"node" => "b", "board" => "another"})
    assert {:error, _} = edit(moved, "result", %{"node" => "unknown"})
    assert {:error, _} = edit(moved, "move", %{"node" => "b", "x" => nil, "y" => 20})
  end

  test "one result can supply multiple inputs and each step can wait for several results" do
    switched =
      graph()
      |> change("result", %{"node" => "a"})
      |> change("connect", %{"node" => "c", "port" => "data"})

    assert Graph.node(switched, "c").data == "a"
    assert Graph.node(switched, "b").data == "a"
    assert switched.pending == nil

    next =
      switched
      |> change("result", %{"node" => "b"})
      |> change("connect", %{"node" => "c", "port" => "needs"})

    assert Graph.node(next, "c").needs == ["a", "b"]
    assert Graph.node(next, "c").data == "a"
    without_a = change(next, "remove", %{"node" => "a"})
    assert Graph.node(without_a, "c").needs == ["b"]
    assert Graph.node(without_a, "c").data == nil
    refute Map.has_key?(without_a.layout, "a")
  end

  test "reject cycles, including self links, and cancel without losing connections" do
    pending = change(graph(), "result", %{"node" => "c"})

    for port <- ["needs", "data"], target <- ["a", "b", "c"] do
      assert {:error, message} = edit(pending, "connect", %{"node" => target, "port" => port})
      assert message =~ "cycle"
    end

    cancelled = change(pending, "cancel", %{})
    assert cancelled.nodes == graph().nodes
    assert {:error, _} = edit(cancelled, "connect", %{"node" => "a", "port" => "needs"})
  end

  test "all 13 declarations fit on the canvas and keep their input and output rules" do
    draft =
      Enum.reduce(Graph.kinds(), Graph.new!("gallery", []), fn kind, draft ->
        change(draft, "add", %{"kind" => kind})
      end)

    assert length(draft.nodes) == 13
    assert Enum.uniq(Map.values(draft.layout)) |> length() == 13
    assert {:error, _} = edit(draft, "result", %{"node" => "handoff-1"})
    assert {:error, _} = edit(draft, "add", %{"kind" => "custom"})

    pending = change(draft, "result", %{"node" => "step-1"})

    for kind <- ~w(await timer selection) do
      id = kind <> "-1"
      assert {:error, _} = edit(pending, "connect", %{"node" => id, "port" => "data"})
      assert {:ok, _} = edit(pending, "connect", %{"node" => id, "port" => "needs"})
    end
  end

  test "validate inspector changes as one edit, including edits to existing dependencies" do
    form = %{"node" => "c", "revision" => "0", "label" => " Final check ", "data" => ""}
    changed = change(graph(), "apply", form)
    assert %{label: "Final check", data: nil, needs: []} = Graph.node(changed, "c")

    for invalid <- [
          %{"label" => " "},
          %{"data" => "missing"},
          %{"needs" => "a"},
          %{"needs" => ["a", "a"]},
          %{"needs" => ["c"]}
        ] do
      assert {:error, _} = edit(graph(), "apply", Map.merge(form, invalid))
    end

    assert_raise ArgumentError, fn -> Graph.new!("invalid id", []) end
    assert_raise ArgumentError, fn -> Graph.new!("bad", graph().nodes ++ graph().nodes) end
  end
end
