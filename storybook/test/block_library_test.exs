defmodule JidokaUIStorybook.BlockLibraryTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.BlockLibraryStory, as: Story
  alias Jidoka.UI.Recipes

  setup do
    {:ok, socket} = Story.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    %{socket: socket}
  end

  defp event(socket, name, params \\ %{}) do
    {:noreply, next} = Story.handle_event(name, params, socket)
    next
  end

  defp select(socket, id), do: event(socket, "recipe", %{"id" => id})
  defp html(socket), do: Story.render(socket.assigns) |> Phoenix.LiveViewTest.rendered_to_string()

  test "code mode keeps the example and links to the components in its HEEx", %{socket: s} do
    room = event(s, "room")
    code = event(room, "toggle_preview")
    assert code.assigns.hide_preview
    assert html(code) =~ "component_library?theme=standard#Chat.composer"
    assert html(code) =~ "component_library?theme=standard#Chat.message"
    assert html(code) =~ "Show preview"
    assert event(code, "toggle_preview").assigns.views == room.assigns.views
    picker = select(code, "blocks/application/inference_selector")
    assert picker.assigns.hide_preview
    assert html(picker) =~ "component_library?theme=standard#Inference.selector"
    refute html(picker) =~ "#Chat.message"
  end

  test "the library opens first and each recipe has a comparison and matching sources", %{
    socket: s
  } do
    assert hd(JidokaUIStorybook.Catalog.leaves()).path == "/block_library"
    assert Enum.map(s.assigns.recipes, & &1.module) == Recipes.all()
    s = event(s, "compare")

    for mod <- Recipes.all() do
      socket = select(s, mod.definition().name)
      sources = socket.assigns.sources
      assert sources["Spark DSL"] =~ "block :"
      assert sources["HEEx"] =~ "<"
      assert sources["Events"] != ""

      assert JSV.valid?(
               Jason.decode!(sources["JSON"]),
               JSV.build!(Jason.decode!(sources["Schema"]))
             )

      assert Jason.decode!(sources["JSON"]) == mod.recipe()
      page = html(socket)
      ids = Regex.scan(~r/\sid="([^"]+)"/, page) |> Enum.map(&List.last/1)
      assert ids == Enum.uniq(ids)
      assert ~w(blocks-manual blocks-spark blocks-json) -- ids == []

      for tab <- socket.assigns.tabs -- ["Both"] do
        assert html(event(socket, "source", %{"view" => tab})) =~ tab <> " source"
      end
    end
  end

  test "find a block, compare both sources and switch to a direct HEEx example", %{socket: s} do
    assert html(s) =~ "Find a block"
    assert s.assigns.tab == "Both"
    only_dsl = event(s, "search", %{"status" => "Spark DSL"})
    assert Enum.map(only_dsl.assigns.results, & &1.module) == Recipes.all()
    both = event(only_dsl, "source", %{"view" => "Both"})
    assert html(both) =~ "Spark DSL source"
    assert html(both) =~ "HEEx source"
    results = event(both, "search", %{"q" => "inference selector"})
    assert results.assigns.entry.id == "blocks/application/inference_selector"
    assert results.assigns.tabs == ["HEEx"]
    assert results.assigns.sources["HEEx"] =~ "selector"
    assert event(results, "recipe", %{"id" => "../../mix.exs"}) == results
  end

  test "filtered rows cannot be edited by a hidden or late action", %{socket: s} do
    s = select(s, "record_workbench")
    filtered = event(s, "filter", %{"query" => "TEST"})
    assert [%{"id" => "three"}] = filtered.assigns.display["record"]["list"]["rows"]
    assert length(filtered.assigns.data["record"]["list"]["rows"]) == 2

    edit = %{
      "surface_id" => "preview",
      "region_id" => "record_workbench",
      "action_id" => "edit",
      "values" => %{"id" => "one"},
      "region_revision" => filtered.assigns.revision
    }

    assert event(filtered, "jido_ui.action", edit).assigns.notice =~ "Old"
    back = filtered |> select("decisions") |> select("record_workbench")
    assert event(back, "jido_ui.action", edit).assigns.notice =~ "Old"

    assert event(back, "jido_ui.action", %{edit | "region_revision" => back.assigns.revision}).assigns.editing ==
             "one"

    assert select(s, "unknown") == s
  end
end
