defmodule JidokaUIStorybook.CatalogTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.{BlockExamplesStory, ComponentRegistry, Recipe, ConversationsStory}

  test "the registry and block library point to real examples" do
    rows = ComponentRegistry.entries()
    assert Enum.all?(rows, &is_binary(&1.guidance))
    assert Enum.uniq_by(rows, & &1.name) == rows
    assert Enum.find(rows, &(&1.name == "Field.input")).path == "/components/forms/input"
    assert Enum.find(rows, &(&1.name == "Theme.scope")).path == "/components/layout/theme_scope"

    for {_, _, group} <- BlockExamplesStory.groups(),
        {_, _, path, parts} <- group,
        {_, link} <- [{"example", path} | parts] do
      assert File.regular?("stories#{link}.story.exs"), link
    end

    assert "JidokaChatComposer" in Recipe.build("blocks/chat/small_room").hooks
  end

  test "results from a different query or a previous room cannot replace the current list" do
    {:ok, s} = ConversationsStory.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    {:noreply, s} = ConversationsStory.handle_event("search", %{"query" => "b"}, s)
    first = s.assigns.pending
    {:noreply, s} = ConversationsStory.handle_event("search", %{"query" => "build"}, s)
    last = s.assigns.pending
    assert {:noreply, ^s} = ConversationsStory.handle_info({:results, first, "release", "b"}, s)
    {:noreply, s} = ConversationsStory.handle_info({:results, last, "release", "build"}, s)
    assert [%{id: "build"}] = s.assigns.results
    {:noreply, s} = ConversationsStory.handle_event("room", %{"id" => "help"}, s)

    assert {:noreply, ^s} =
             ConversationsStory.handle_info({:results, last, "release", "build"}, s)

    assert [%{id: "draft"}] = s.assigns.results
  end
end
