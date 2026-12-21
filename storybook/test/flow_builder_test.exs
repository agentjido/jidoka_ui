defmodule JidokaUIStorybook.FlowBuilderTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.FlowBuilderStory, as: Story

  defp event(socket, name, params \\ %{}) do
    {:noreply, next} = Story.handle_event(name, params, socket)
    next
  end

  test "edit the release review, undo, load the jury and start over" do
    {:ok, socket} = Story.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    original = socket.assigns.graph
    assert original.selected == "decide"

    assert Story.render(socket.assigns) |> Phoenix.LiveViewTest.rendered_to_string() =~
             "Release gate"

    edit = %{"board" => original.id, "revision" => "0", "op" => "remove", "node" => "checks"}
    removed = event(socket, "edit", edit)
    assert length(removed.assigns.graph.nodes) == 3
    restored = event(removed, "undo")
    assert restored.assigns.graph.nodes == original.nodes
    stale = event(restored, "edit", edit)
    assert stale.assigns.error =~ "changed"
    assert stale.assigns.graph == restored.assigns.graph
    jury = event(stale, "jury")
    assert Enum.map(jury.assigns.graph.nodes, & &1.id) == ~w(discussion beliefs votes consensus)
    assert jury.assigns.error == nil
    empty = event(jury, "new")
    assert empty.assigns.graph.nodes == []
    assert event(empty, "undo").assigns.graph.nodes == jury.assigns.graph.nodes
    assert event(empty, "reset").assigns.graph.nodes == original.nodes
  end
end
