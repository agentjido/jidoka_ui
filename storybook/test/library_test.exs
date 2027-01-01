defmodule JidokaUIStorybook.LibraryTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.{ComponentRegistry, Library, Recipe}

  test "the overview compares one palette in both modes and keeps controls in sync" do
    alias JidokaUIStorybook.OverviewStory, as: Story
    {:ok, socket} = Story.mount(%{}, %{"theme" => :paper}, %Phoenix.LiveView.Socket{})
    html = fn s -> Story.render(s.assigns) |> Phoenix.LiveViewTest.rendered_to_string() end
    page = html.(socket)
    assert length(Regex.scan(~r/data-jidoka-palette="paper"/, page)) == 2

    for mode <- ~w(light dark) do
      assert page =~ ~s(data-jidoka-theme="#{mode}")
      assert page =~ ~s(id="alias-#{mode}")
    end

    ids = Regex.scan(~r/\sid="([^"]+)"/, page) |> Enum.map(&List.last/1)
    assert ids == Enum.uniq(ids)
    assert page =~ "Already in use"
    assert length(Regex.scan(~r/aria-pressed="true"/, page)) == 2
    assert length(Regex.scan(~r/aria-pressed="false"/, page)) == 4
    {:noreply, ready} = Story.handle_event("filter", %{"status" => "Ready"}, socket)
    assert html.(ready) =~ "Atlas"
    refute html.(ready) =~ "C02"
    {:noreply, all} = Story.handle_event("select-visible", %{}, ready)
    assert html.(all) =~ "Clear visible"
    assert html.(all) =~ "3 selected"
    {:noreply, cleared} = Story.handle_event("select-visible", %{}, all)
    assert cleared.assigns.selected == ["C02"]

    {:noreply, edited} =
      Story.handle_event(
        "change",
        %{"alias" => "river", "mode" => "Manual", "search" => "Atlas"},
        ready
      )

    refute html.(edited) =~ "Already in use"
    refute html.(edited) =~ "Grove"
    {:noreply, reset} = Story.handle_event("reset", %{}, edited)
    assert html.(reset) == page
  end

  test "the size container fills its track in the centered sample grid" do
    css = File.read!(Path.expand("../priv/static/preview/library.css", __DIR__))
    assert css =~ ~r/\.library-sample > \.jidoka-container \{\s*justify-self: stretch;/
  end

  test "each component with limited extension points explains where to style it" do
    for row <- ComponentRegistry.entries() do
      names = Enum.map(row.attributes, & &1["name"])
      limited = "class" not in names or "rest" not in names
      assert limited == is_binary(row.extension_note), row.name
    end
  end

  test "Slate Graphite appears in the toolbar, both overview modes and the component preview" do
    alias JidokaUIStorybook.{Catalog, OverviewStory, ThemeScopeStory}
    assert Catalog.config(:themes)[:"slate-graphite"][:name] == "Slate Graphite"

    {:ok, socket} =
      OverviewStory.mount(%{}, %{"theme" => :"slate-graphite"}, %Phoenix.LiveView.Socket{})

    page = OverviewStory.render(socket.assigns) |> Phoenix.LiveViewTest.rendered_to_string()
    assert page =~ ~s(href="/storybook/overview?theme=slate-graphite")
    assert length(Regex.scan(~r/data-jidoka-palette="slate-graphite"/, page)) == 2

    for mode <- ~w(light dark) do
      assert page =~ ~s(data-jidoka-theme="#{mode}")
    end

    preview = Enum.find(ThemeScopeStory.variations(), &(&1.id == :slate_graphite_dark))
    assert preview.attributes == %{mode: "dark", palette: "slate-graphite", typography: "compact"}
  end

  test "the appearance example keeps typography independent of density and color mode" do
    alias JidokaUIStorybook.AppearanceStory, as: Story
    {:ok, socket} = Story.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    assert socket.assigns.typography == "default"

    for palette <- ~w(slate slate-graphite),
        density <- ~w(default compact),
        size <- ~w(default compact),
        mode <- ~w(light dark system) do
      params = %{"mode" => mode, "palette" => palette, "density" => density, "typography" => size}
      {:noreply, next} = Story.handle_event("appearance", %{"appearance" => params}, socket)
      page = Story.render(next.assigns) |> Phoenix.LiveViewTest.rendered_to_string()
      assert page =~ ~s(name="appearance[typography]")
      assert page =~ ~s(data-jidoka-typography="#{size}")
      assert page =~ ~s(data-jidoka-density="#{density}")
      assert page =~ ~s(data-jidoka-theme="#{mode}")
      assert page =~ ~s(data-jidoka-palette="#{palette}")
      assert page =~ "Slate Graphite"
      assert page =~ "Review the remaining check"
    end
  end

  test "invalid or incomplete preview settings keep the last selected typography" do
    alias JidokaUIStorybook.AppearanceStory, as: Story
    {:ok, socket} = Story.mount(%{}, %{}, %Phoenix.LiveView.Socket{})

    valid = %{
      "mode" => "dark",
      "palette" => "slate",
      "density" => "default",
      "typography" => "compact"
    }

    {:noreply, selected} = Story.handle_event("appearance", %{"appearance" => valid}, socket)

    for key <- Map.keys(valid),
        invalid <- [Map.delete(valid, key), Map.put(valid, key, "invalid")] do
      assert {:noreply, ^selected} =
               Story.handle_event("appearance", %{"appearance" => invalid}, selected)
    end
  end

  test "the reference includes each appearance and distinct control IDs" do
    html =
      JidokaUIStorybook.ThemeMatrixStory.render(%{__changed__: %{}})
      |> Phoenix.LiveViewTest.rendered_to_string()

    for size <- ~w(default compact) do
      assert html =~ ~s(id="type-#{size}")
      assert html =~ ~s(data-jidoka-typography="#{size}")
    end

    for palette <- Jidoka.UI.Theme.palettes() ++ ["studio"],
        mode <- ~w(light dark),
        density <- ~w(default compact) do
      id = Enum.join([palette, mode, density], "-")
      assert html =~ ~s(id="name-#{id}")
      assert html =~ ~s(id="alias-#{id}")
    end

    ids = Regex.scan(~r/\sid="([^"]+)"/, html) |> Enum.map(&List.last/1)
    assert ids == Enum.uniq(ids)
    assert html =~ "This alias is in use."
    assert html =~ "Room summary"
  end

  test "a button preview has an explicit variation in the registry" do
    row = Enum.find(ComponentRegistry.entries(), &(&1.name == "Button.button"))
    assert Library.story(row).variation == "primary"
  end

  test "one component selection opens one variation and its matching HEEx" do
    components = Library.entries(:components)
    assert Enum.map(components, & &1.id) == Enum.map(ComponentRegistry.entries(), & &1.name)
    button = Enum.find(components, &(&1.id == "Button.button"))
    view = Library.story(button)
    assert "secondary" in view.variations
    assert view.heex =~ "Save changes"
    assert view.heex =~ "<Jidoka.UI.Button.button>"
    assert Library.frame(button, view, "plum", "light", false) =~ "variation_id=primary"
    secondary = Library.story(button, "secondary")
    assert secondary.heex =~ "Preview"
    refute secondary.heex =~ "Save changes"
    assert Library.frame(button, secondary, "plum", "dark", true) =~ "variation_id=secondary"
    assert Library.story(button, "not_a_variation").variation == "primary"
  end

  test "each function with a shared story has its own focused HEEx" do
    shared =
      Library.entries(:components)
      |> Enum.group_by(& &1.path)
      |> Map.values()
      |> Enum.filter(&(length(&1) > 1))
      |> List.flatten()

    for row <- shared do
      view = Library.story(row)
      assert view.sample, row.name
      assert view.heex =~ row.name

      assert JidokaUIStorybook.Demo.Samples.render(row.name, %{__changed__: %{}, notice: nil})
             |> Phoenix.LiveViewTest.rendered_to_string()
             |> String.trim() != ""
    end
  end

  test "all block stories have real HEEx and only approved recipes advertise Spark" do
    rows = Library.entries(:blocks)
    assert Enum.count(rows, &(&1.status == "Spark DSL")) == length(Jidoka.UI.Recipes.all())

    paths =
      for r <- rows, r.kind == :block do
        assert Library.story(r).heex =~ "<", r.id
        r.id
      end

    assert Enum.sort(paths) == Recipe.paths() -- ["blocks/recipes"]
  end

  test "filter and reset keep one live example and one matching code panel" do
    alias JidokaUIStorybook.ComponentLibraryStory, as: Story
    {:ok, s} = Story.mount(%{}, %{"theme" => :plum}, %Phoenix.LiveView.Socket{})

    html = fn socket ->
      Story.render(socket.assigns) |> Phoenix.LiveViewTest.rendered_to_string()
    end

    assert s.assigns.entry.name == "Button.button"
    assert html.(s) =~ "variation_id=primary"
    assert html.(s) =~ ~s(aria-label="Message · Chat")
    assert html.(s) =~ ~s(aria-label="Message · Content")
    assert html.(s) =~ "ignore_attrs"
    assert length(Regex.scan(~r/<iframe\b/, html.(s))) == 1
    {:noreply, exact} = Story.handle_event("search", %{"q" => "Chat.message"}, s)
    assert exact.assigns.entry.name == "Chat.message"
    {:noreply, more} = Story.handle_event("variation", %{"id" => "secondary"}, s)
    assert html.(more) =~ "variation_id=secondary"
    assert html.(more) =~ "theme=plum"

    {:noreply, filtered} =
      Story.handle_event("search", %{"q" => "on_follow_change", "family" => "Chat"}, s)

    assert filtered.assigns.entry.name == "Chat.transcript"
    refute html.(filtered) =~ "Use stable IDs"
    {:noreply, info} = Story.handle_event("source", %{"view" => "API"}, filtered)
    assert html.(info) =~ "Use stable IDs"
    assert html.(info) =~ "on_follow_change"
    {:noreply, empty} = Story.handle_event("search", %{"q" => "does not exist xyz"}, filtered)
    refute html.(empty) =~ "<iframe"
    assert html.(empty) =~ "No matching components"
    {:noreply, reset} = Story.handle_event("clear", %{}, empty)
    assert reset.assigns.results == s.assigns.rows
  end

  test "all public functions supply source and valid preview links for the selected story" do
    for row <- Library.entries(:components) do
      story = Library.story(row)
      assert is_binary(story.heex) and String.contains?(story.heex, "<"), row.id

      if story.variations != [] do
        assert story.heex =~ "<Jidoka.UI." <> row.name, row.id
        assert story.variation == hd(story.variations)
        assert Library.frame(row, story, "standard", "light", false) =~ "variation_id="
      end
    end
  end
end
