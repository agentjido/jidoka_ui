defmodule JidokaUIStorybook.LibraryBrowser do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI.{Authoring, Blocks, Button, Content, Icon, Recipe}
  alias JidokaUIStorybook.Demo.{Appearance, BlockPreview, ManualBlocks, Samples}
  alias JidokaUIStorybook.{ComponentRegistry, Library, Starters}
  alias PhoenixStorybook.Rendering.CodeRenderer

  @recipe_tabs ["Start", "HEEx", "Spark DSL", "Both", "JSON", "Schema", "Configuration", "Events"]
  @empty %{q: "", family: "", status: ""}

  def start(socket, kind, session) do
    components = ComponentRegistry.entries()
    rows = Library.entries(kind, components)
    palette = to_string(session["theme"] || Jidoka.UI.Theme.default_palette())
    results = Library.filter(rows, @empty)
    first = Enum.find(results, hd(results), &(&1.id == "Button.button"))

    socket =
      assign(socket,
        kind: kind,
        palette: palette,
        appearance: Appearance.initial(palette),
        rows: rows,
        component_names: if(kind == :blocks, do: Library.component_names(components)),
        results: results,
        filters: @empty,
        recipes: Library.recipes(),
        families: Enum.uniq_by(rows, & &1.family),
        statuses: Enum.uniq_by(rows, & &1.status),
        compare: false,
        hide_preview: false,
        tab: "Start",
        notice: nil
      )

    {:ok, select(socket, first)}
  end

  defp select(%{assigns: %{entry: %{id: id}}} = socket, %{id: id}), do: socket
  defp select(socket, %{kind: :recipe} = entry), do: select_recipe(socket, entry)
  defp select(socket, entry), do: select_story(socket, entry, nil)

  defp select_story(socket, entry, variation) do
    story = Library.story(entry, variation)

    {starter, details, tabs} =
      case entry.kind do
        :component ->
          {Starters.component(entry.name), %{}, ["HEEx", "API"]}

        :block ->
          {starter, config, events} = block_details(entry, story)

          {starter, %{"Configuration" => config, "Events" => events},
           ["HEEx", "Configuration", "Events"]}
      end

    sources = Map.put(details, "HEEx", story.heex)
    sources = if story[:host], do: Map.put(sources, "LiveView", story.host), else: sources
    sources = if starter, do: Map.put(sources, "Start", String.trim(starter)), else: sources
    tabs = if starter, do: ["Start" | tabs], else: tabs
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

  defp block_details(_, %{control: control, selected: variation}) do
    start = Starters.control(control, variation)

    config =
      for a <- control.attrs, a.required or Map.has_key?(variation.attributes, a.name) do
        value = Map.get(variation.attributes, a.name, :generated_id)

        "#{a.name}  ·  #{if a.required, do: "required", else: "optional"}\n#{inspect(value, pretty: true, limit: :infinity)}"
      end

    events =
      for a <- control.attrs, String.starts_with?(to_string(a.name), "on_") do
        "#{a.name}  ·  #{variation.attributes[a.name] || "not set"}\n#{a.doc}"
      end

    slots = for slot <- control.slots, slot.required, do: "Required slot  ·  #{slot.name}"
    {start, Enum.join(config ++ slots, "\n\n"), event_text(events)}
  end

  defp block_details(entry, story) do
    start = Starters.example(Path.basename(entry.id))
    details = JidokaUIStorybook.Recipe.example_details(story.module)
    inputs = Regex.scan(~r/@[a-z][a-z_0-9]*/, start) |> List.flatten() |> Enum.uniq()

    config =
      Enum.join(
        [
          entry.description,
          "Host assigns for Start",
          list(inputs),
          "Hooks in the initial preview",
          list(details.hooks)
        ],
        "\n"
      )

    events =
      for e <- details.events do
        keys = if e.values == [], do: "", else: "  ·  " <> Enum.join(e.values, ", ")
        "#{e.name}  ·  #{e.trigger}#{keys}"
      end

    extras =
      case entry.id do
        "blocks/application/flow_builder" ->
          [
            "edit  ·  board, revision, op and step fields",
            "Pass the event to Jidoka.UI.FlowBuilder.Graph.change/2 after the host checks access."
          ]

        "blocks/marketing/contact" ->
          ["send-contact  ·  contact[name], contact[email], contact[message]"]

        "blocks/shared/upload_queue" ->
          ["cancel  ·  upload, ref"]

        _ ->
          []
      end

    {start, config, event_text(events ++ extras)}
  end

  defp list([]), do: "None"
  defp list(values), do: Enum.join(values, ", ")

  defp event_text([]),
    do: "No event is listed for this preview. Check the full story for other states."

  defp event_text(events), do: Enum.join(events, "\n\n")

  defp current_tab(%{assigns: %{tab: "HEEx", tabs: tabs}}, ["Start" | _]) do
    if "Start" in tabs, do: "HEEx", else: "Start"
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
      sources: %{
        "Start" => String.trim(Starters.recipe(entry.group)),
        "Spark DSL" => entry.source,
        "JSON" => json,
        "HEEx" => ManualBlocks.source(entry.group),
        "Schema" => Jason.encode!(Recipe.schema(policy), pretty: true),
        "Events" => Enum.join(operations, "\n")
      }
    )
    |> BlockPreview.start(definition, entry.group)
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

  # A saved link can select a pattern outside the initial task list.
  def handle_event("open-link", %{"id" => id}, socket) do
    case Enum.find(socket.assigns.rows, &(&1.id == id)) do
      nil ->
        {:noreply, socket}

      entry ->
        filters =
          if entry[:type] in [:control, :pattern],
            do: %{@empty | family: entry.family},
            else: @empty

        results = Library.filter(socket.assigns.rows, filters)
        {:noreply, socket |> assign(filters: filters, results: results) |> select(entry)}
    end
  end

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

  def handle_event("appearance", params, socket), do: Appearance.change(params, socket)

  def handle_event(event, _, %{assigns: %{story: %{sample: true}}} = socket),
    do: {:noreply, assign(socket, :notice, "Local event · " <> event)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp source(%{entry: %{kind: :recipe}} = s, "Configuration"),
    do: s.display |> Map.take([s.entry.group]) |> Jason.encode!(pretty: true)

  defp source(s, tab), do: s.sources[tab]

  defp summary(description), do: hd(String.split(description, ~r/(?<=\.)\s+/, parts: 2))

  defp highlighted(text, "Spark DSL"), do: CodeRenderer.render_code_block(text, :elixir)
  defp highlighted(text, "LiveView"), do: CodeRenderer.render_code_block(text, :elixir)

  defp highlighted(text, tab) when tab in ["HEEx", "Start"],
    do: CodeRenderer.render_code_block(text, :heex)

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
      <p :if={@entry.extension_note}>{@entry.extension_note}</p>
      <div
        :for={
          {label, rows} <- [
            {"Required attributes", Enum.filter(@entry.attributes, & &1["required"])},
            {"Optional attributes", Enum.reject(@entry.attributes, & &1["required"])},
            {"Slots", @entry.slots}
          ]
        }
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
