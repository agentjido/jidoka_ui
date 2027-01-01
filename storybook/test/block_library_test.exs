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

  test "five destinations keep every original story resolvable" do
    alias JidokaUIStorybook.Catalog

    assert Enum.map(Catalog.content_tree(), & &1.name) == [
             "Overview",
             "Blocks",
             "Components",
             "Examples",
             "Design System"
           ]

    for story <- Catalog.leaves() do
      assert Catalog.find_entry_by_path(story.path) == story
      assert {:ok, _} = Catalog.load_story(String.trim_leading(story.path, "/"))
    end
  end

  test "start with tasks and find a control or pattern by link and search", %{socket: s} do
    assert Enum.frequencies_by(s.assigns.rows, & &1.type) == %{task: 23, control: 45, pattern: 15}
    assert length(s.assigns.results) == 23
    assert Enum.all?(s.assigns.results, &(&1.type == :task))
    assert length(event(s, "search", %{"family" => "*"}).assigns.results) == 83

    assert event(s, "search", %{"q" => "Agent.card"}).assigns.entry.id ==
             "blocks/agentic/agents/agent_card"

    assert event(s, "open-link", %{"id" => "invalid"}) == s

    for id <- ~w(blocks/components/command_scopes blocks/agentic/agents/agent_card) do
      linked = event(s, "open-link", %{"id" => id})
      assert linked.assigns.entry.id == id
      assert linked.assigns.entry in linked.assigns.results
      assert event(linked, "clear").assigns.results == s.assigns.results
    end
  end

  test "every starter compiles against the public API and all blocks explain configuration and events",
       %{socket: s} do
    alias JidokaUIStorybook.{ComponentLibraryStory, LibraryBrowser}
    {:ok, components} = ComponentLibraryStory.mount(%{}, %{}, %Phoenix.LiveView.Socket{})

    code =
      for initial <- [s, components],
          row <- initial.assigns.rows,
          row.kind != :component or
            row.id in ~w(Inference.selector Auth.password_form Command.palette Controls.combobox Field.input DatePicker.date_picker) do
        {:noreply, selected} =
          LibraryBrowser.handle_event("open-link", %{"id" => row.id}, initial)

        a = selected.assigns
        assert a.entry.id == row.id
        assert a.sources["Start"] =~ "<Jidoka.UI.", row.id

        if row.kind != :component do
          assert a.sources["Configuration"] != "", row.id
          assert a.sources["Events"] != "", row.id
          assert html(selected) =~ "Start source", row.id
        end

        a.sources["Start"]
      end

    # Compile only package-owned snippets. No submitted code or agent input.
    assert length(code) == 89

    calls =
      for {src, n} <- Enum.with_index(code) do
        name = String.to_atom("sample_#{n}")

        quote do
          def unquote(name)(var!(assigns)) do
            unquote({:sigil_H, [], [{:<<>>, [], [src]}, []]})
          end
        end
      end

    {_, warnings} =
      Code.with_diagnostics(fn ->
        ast =
          quote do
            use Phoenix.Component
            unquote_splicing(calls)
          end

        Module.create(StarterCheck, ast, Macro.Env.location(__ENV__))
      end)

    assert warnings == []
  end

  test "settings stay independent across preview types and preserve the draft", %{socket: s} do
    settings = %{
      "mode" => "dark",
      "palette" => "ocean",
      "density" => "compact",
      "typography" => "default"
    }

    dark = event(s, "appearance", settings)
    assert dark.assigns.views == s.assigns.views
    assert dark.assigns.revision == s.assigns.revision
    assert html(dark) =~ ~s(data-jidoka-palette="ocean")
    assert html(dark) =~ ~s(data-jidoka-theme="dark")
    assert html(dark) =~ ~s(data-jidoka-density="compact")
    assert html(dark) =~ ~s(data-jidoka-typography="default")
    assert html(dark) =~ ~s(aria-label="Preview typography")
    refute html(dark) =~ "data-jidoka-custom"

    compact =
      event(dark, "appearance", %{settings | "density" => "default", "typography" => "compact"})

    assert html(compact) =~ ~s(data-jidoka-typography="compact")
    assert html(compact) =~ ~s(data-jidoka-density="default")
    assert compact.assigns.views == dark.assigns.views
    assert compact.assigns.revision == dark.assigns.revision
    assert event(compact, "appearance", %{settings | "typography" => "tiny"}) == compact
    assert event(dark, "appearance", %{settings | "mode" => "wrong"}) == dark
    assert event(dark, "appearance", %{"density" => "default"}) == dark

    custom = event(dark, "appearance", %{settings | "palette" => "studio", "mode" => "light"})
    story = select(custom, "blocks/application/inference_selector")
    assert html(story) =~ ~s(data-jidoka-custom="studio")
    assert html(story) =~ ~s(data-jidoka-theme="light")
    assert select(story, "inference_settings").assigns.appearance == custom.assigns.appearance
  end

  test "task labels distinguish record examples and keep deep links", %{socket: s} do
    assert select(s, "blocks/application/record_workbench").assigns.entry.label ==
             "Bulk Record Actions"

    assert select(s, "record_workbench").assigns.entry.label == "Record Editor Workspace"

    assert event(s, "search", %{"q" => "bulk record"}).assigns.entry.id ==
             "blocks/application/record_workbench"

    assert event(s, "search", %{"q" => "chat.send"}).assigns.entry.id == "small_chat_room"
  end

  test "code mode keeps the example and links to the components in its HEEx", %{socket: s} do
    room = event(s, "room")
    code = event(room, "toggle_preview")
    assert code.assigns.hide_preview
    assert html(code) =~ "component_library?theme=mineral#Chat.composer"
    assert html(code) =~ "component_library?theme=mineral#Chat.message"
    assert html(code) =~ "Show preview"
    assert event(code, "toggle_preview").assigns.views == room.assigns.views
    picker = select(code, "blocks/application/inference_selector")
    assert picker.assigns.hide_preview
    assert html(picker) =~ "component_library?theme=mineral#Inference.selector"
    refute html(picker) =~ "#Chat.message"
  end

  test "the overview opens first and each recipe has a comparison and matching sources", %{
    socket: s
  } do
    assert hd(JidokaUIStorybook.Catalog.leaves()).path == "/overview"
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
    assert s.assigns.tab == "Start"
    only_dsl = event(s, "search", %{"status" => "Spark DSL"})
    assert Enum.sort(Enum.map(only_dsl.assigns.results, & &1.module)) == Enum.sort(Recipes.all())
    both = event(only_dsl, "source", %{"view" => "Both"})
    assert html(both) =~ "Spark DSL source"
    assert html(both) =~ "HEEx source"
    results = event(both, "search", %{"q" => "inference selector"})
    assert results.assigns.entry.id == "blocks/application/inference_selector"
    assert results.assigns.tabs == ["Start", "HEEx", "Configuration", "Events"]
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
