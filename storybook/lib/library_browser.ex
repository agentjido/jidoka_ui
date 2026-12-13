defmodule JidokaUIStorybook.LibraryBrowser do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI.{Authoring, Blocks, Button, Content, Icon, Recipe, Theme}
  alias JidokaUIStorybook.Demo.{Appearance, BlockPreview, ManualBlocks, Samples}
  alias JidokaUIStorybook.Library
  alias PhoenixStorybook.Rendering.CodeRenderer

  @recipe_tabs ["HEEx", "Spark DSL", "Both", "JSON", "Schema", "Configuration", "Events"]
  @empty %{q: "", family: "", status: ""}

  def start(socket, kind, session) do
    rows = Library.entries(kind)
    first = Enum.find(rows, hd(rows), &(&1.id == "Button.button"))

    socket =
      assign(socket,
        kind: kind,
        palette: to_string(session["theme"] || "standard"),
        rows: rows,
        component_names: if(kind == :blocks, do: Library.component_names()),
        results: rows,
        filters: @empty,
        recipes: Library.recipes(),
        families: Enum.uniq_by(rows, & &1.family),
        statuses: Enum.uniq_by(rows, & &1.status),
        dark: false,
        compact: false,
        compare: false,
        hide_preview: false,
        tab: "Both",
        notice: nil
      )

    {:ok, select(socket, first)}
  end

  defp select(%{assigns: %{entry: %{id: id}}} = socket, %{id: id}), do: socket
  defp select(socket, %{kind: :recipe} = entry), do: select_recipe(socket, entry)
  defp select(socket, entry), do: select_story(socket, entry, nil)

  defp select_story(socket, entry, variation) do
    story = Library.story(entry, variation)
    sources = %{"HEEx" => story.heex}
    sources = if story[:host], do: Map.put(sources, "LiveView", story.host), else: sources
    tabs = if entry.kind == :component, do: ["HEEx", "API"], else: ["HEEx"]
    tabs = if story[:host], do: tabs ++ ["LiveView"], else: tabs

    assign(socket,
      entry: entry,
      story: story,
      tabs: tabs,
      sources: sources,
      tab: current_tab(socket, tabs),
      compare: false,
      notice: nil
    )
  end

  defp current_tab(%{assigns: %{tab: current}}, tabs) do
    if current in tabs, do: current, else: hd(tabs)
  end

  defp select_recipe(socket, entry) do
    # Only a module on the server can select the policy for this example.
    definition = entry.module.definition()
    nodes = Map.values(definition.nodes)
    events = for node <- nodes, {key, _} <- node.events, do: {node.component, key}
    policy = Blocks.policy!(Enum.map(nodes, & &1.component), events)
    json = Jason.encode!(entry.module.recipe(), pretty: true)
    {:ok, ^definition} = Authoring.validate(policy, definition)
    {:ok, ^definition} = Recipe.from_json(policy, json)

    groups =
      for n <- nodes, String.contains?(n.component, "."), do: hd(String.split(n.component, "."))

    operations =
      for key <- Enum.sort(events) do
        {cap, inputs} = Blocks.events()[key]
        cap <> "(" <> Enum.join(inputs, ", ") <> ")"
      end

    socket
    |> assign(
      entry: entry,
      tabs: @recipe_tabs,
      tab: current_tab(socket, @recipe_tabs),
      story: nil,
      groups: groups,
      sources: %{
        "Spark DSL" => entry.source,
        "JSON" => json,
        "HEEx" => ManualBlocks.source(entry.id),
        "Schema" => Jason.encode!(Recipe.schema(policy), pretty: true),
        "Events" => Enum.join(operations, "\n")
      }
    )
    |> BlockPreview.start(definition)
  end

  def handle_event("search", params, socket) do
    filters = %{
      q: params["q"] || "",
      family: params["family"] || "",
      status: params["status"] || ""
    }

    s = socket.assigns
    results = Library.filter(s.rows, filters)
    socket = assign(socket, results: results, filters: filters)

    case results do
      [] -> {:noreply, socket}
      [_ | _] -> {:noreply, select(socket, Library.selection(results, filters.q, s.entry.id))}
    end
  end

  def handle_event("clear", _, socket), do: handle_event("search", %{}, socket)

  def handle_event("toggle_preview", _, socket),
    do: {:noreply, update(socket, :hide_preview, &(!&1))}

  def handle_event("recipe", %{"id" => id}, socket) do
    case Enum.find(socket.assigns.results, &(&1.id == id)) do
      nil -> {:noreply, socket}
      entry -> {:noreply, select(socket, entry)}
    end
  end

  def handle_event("variation", %{"id" => id}, %{assigns: %{story: %{variations: ids}}} = socket) do
    if id in ids,
      do: {:noreply, select_story(socket, socket.assigns.entry, id)},
      else: {:noreply, socket}
  end

  def handle_event("source", %{"view" => view}, socket) do
    tabs = socket.assigns.tabs

    if view in tabs,
      do: {:noreply, assign(socket, tab: view)},
      else: {:noreply, socket}
  end

  def handle_event(event, params, %{assigns: %{entry: %{kind: :recipe}}} = socket),
    do: BlockPreview.handle_event(event, params, socket)

  def handle_event(event, params, socket) when event in ~w(mode density),
    do: BlockPreview.handle_event(event, params, socket)

  def handle_event(event, _, %{assigns: %{story: %{sample: true}}} = socket),
    do: {:noreply, assign(socket, :notice, "Local event · " <> event)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp source(s, "Configuration"),
    do: s.display |> Map.take(s.groups) |> Jason.encode!(pretty: true)

  defp source(s, tab), do: s.sources[tab]

  defp summary(description), do: hd(String.split(description, ~r/(?<=\.)\s+/, parts: 2))

  defp highlighted(text, "Spark DSL"), do: CodeRenderer.render_code_block(text, :elixir)
  defp highlighted(text, "LiveView"), do: CodeRenderer.render_code_block(text, :elixir)
  defp highlighted(text, "HEEx"), do: CodeRenderer.render_code_block(text, :heex)

  defp highlighted(text, _) do
    assigns = %{text: text}
    ~H"<pre><code>{@text}</code></pre>"
  end

  defp code_panel(assigns) do
    ~H"""
    <section class="library-code" aria-label={@title <> " source"}>
      <div class="library-code-head">
        <strong>{@title}</strong>
        <Content.copy_button id={"copy-"<>@key} text={@text} label="Copy" />
      </div>
      <div class="library-code-body" tabindex="0" role="region" aria-label={"Read "<>@title}>
        {highlighted(@text, @title)}
      </div>
    </section>
    """
  end

  defp api(assigns) do
    ~H"""
    <div class="library-api">
      <p :if={@entry.description != summary(@entry.description)}>{@entry.description}</p>
      <p>{@entry.guidance}</p>
      <div
        :for={{label, rows} <- [{"Attributes", @entry.attributes}, {"Slots", @entry.slots}]}
        :if={rows != []}
      >
        <h3>{label}</h3>
        <dl>
          <div :for={attr <- rows}>
            <dt>
              <code>{attr["name"]}</code> <span>{attr["type"]}</span>
              <strong :if={attr["required"]}>Required</strong>
            </dt>
            <dd>
              {attr["doc"]}
              <div :if={attr["values"] != nil && attr["values"] != []}>
                <code>{Enum.map_join(attr["values"], ", ", &inspect/1)}</code>
              </div>
            </dd>
          </div>
        </dl>
      </div>
    </div>
    """
  end

  def render(assigns), do: library_browser(assigns)
  embed_templates "library_browser.html"
end
