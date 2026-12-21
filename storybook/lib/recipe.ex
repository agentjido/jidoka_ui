defmodule JidokaUIStorybook.Recipe do
  @moduledoc false
  # Builds a copyable recipe for each block story: a live preview, the source to
  # paste, the host events that the block sends, and the install lines. The
  # source and events come from the story itself, so they cannot drift.

  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Tabs
  alias JidokaUIStorybook.Catalog
  alias PhoenixStorybook.Rendering.{CodeRenderer, ComponentRenderer, RenderingContext}
  alias PhoenixStorybook.Stories.Variation

  @event_attr ~r/\s(phx-(?:click|submit|change|blur|focus|keydown|keyup)|data-on-[a-z-]+)="([^"]+)"/

  @doc "Returns the recipe paths of every block story, sorted."
  def paths do
    root = Path.expand("../stories", __DIR__)

    root
    |> Path.join("blocks/**/*.story.exs")
    |> Path.wildcard()
    |> Enum.map(&(&1 |> Path.relative_to(root) |> String.trim_trailing(".story.exs")))
    |> Enum.sort()
  end

  @doc "Builds the data for one recipe."
  def build(path) do
    {:ok, story} = Catalog.load_story(path)
    Code.ensure_loaded(story)
    base = %{path: path, id: String.replace(path, "/", "-"), name: title(path), doc: doc(story)}

    case story.storybook_type() do
      :component -> Map.merge(base, component(story))
      _ -> Map.merge(base, example(path, story))
    end
  end

  @doc "The same HEEx as the selected Storybook variation, without highlighting."
  def heex(story, variation) do
    Catalog
    |> RenderingContext.build(story, variation, %{}, format: false)
    |> CodeRenderer.render()
    |> to_html()
    |> unescape()
    |> String.trim()
  end

  defp component(story) do
    variation = story.variations() |> Enum.find(&match?(%Variation{}, &1))
    context = RenderingContext.build(Catalog, story, variation, %{})
    html = context |> ComponentRenderer.render() |> to_html()

    plain = heex(story, variation)

    info = Function.info(story.function())
    attrs = info[:module].__components__()[info[:name]].attrs
    docs = for a <- attrs, doc_event?(a), do: {to_string(variation.attributes[a.name]), a.doc}

    %{
      kind: :component,
      variation_id: variation.id,
      module: inspect(info[:module]),
      function: info[:name],
      code: CodeRenderer.render(context),
      copy: plain,
      events: events(html, Map.new(docs)),
      hooks: hooks(html)
    }
  rescue
    error -> %{kind: :component, error: Exception.message(error), events: [], hooks: []}
  end

  defp example(path, story) do
    source = File.read!(Path.expand("../stories/#{path}.story.exs", __DIR__))

    details = example_details(story)

    Map.merge(details, %{
      kind: :example,
      code: CodeRenderer.render_code_block(source, :elixir),
      copy: source
    })
  end

  # Read hooks and initial events only for the chosen example. A LiveComponent
  # can require a connected host, so absence here is not a claim of no events.
  def example_details(story) do
    html =
      try do
        socket = %Phoenix.LiveView.Socket{
          assigns: %{__changed__: %{}, flash: %{}},
          private: %{live_temp: %{}, lifecycle: %Phoenix.LiveView.Lifecycle{}}
        }

        assigns =
          if function_exported?(story, :mount, 3) do
            case story.mount(%{}, %{}, socket) do
              {:ok, socket} -> socket.assigns
              {:ok, socket, _opts} -> socket.assigns
            end
          else
            socket.assigns
          end

        assigns |> story.render() |> to_html()
      rescue
        _error -> ""
      end

    %{events: events(html, %{}), hooks: hooks(html)}
  end

  defp doc_event?(%{name: name, doc: doc}),
    do: String.starts_with?(to_string(name), "on_") and is_binary(doc)

  defp events(html, docs) do
    Regex.scan(~r/<[a-z][^>]*>/, html)
    |> Enum.flat_map(fn [tag] ->
      values =
        Regex.scan(~r/\sphx-value-([a-z0-9_-]+)=/, tag) |> Enum.map(fn [_, key] -> key end)

      for [_, attr, value] <- Regex.scan(@event_attr, tag),
          name = event_name(unescape(value)),
          name != nil do
        %{name: name, trigger: attr, values: values, doc: Map.get(docs, name)}
      end
    end)
    |> Enum.uniq_by(&{&1.name, &1.trigger})
  end

  defp event_name("[" <> _ = js) do
    case Jason.decode(js) do
      {:ok, commands} ->
        Enum.find_value(commands, fn
          ["push", %{"event" => event}] -> event
          _command -> nil
        end)

      _error ->
        nil
    end
  end

  defp event_name("#" <> _anchor), do: nil
  defp event_name(name), do: name

  defp hooks(html) do
    Regex.scan(~r/phx-hook="([^"]+)"/, html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.uniq()
    |> Enum.sort()
  end

  defp to_html(rendered), do: rendered |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()

  defp unescape(text) do
    text
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
  end

  # Turns `code` spans in attribute docs into <code> elements.
  defp code_spans(text) do
    text
    |> String.split("`")
    |> Enum.with_index()
    |> Enum.map(fn
      {part, index} when rem(index, 2) == 1 ->
        ["<code>", Phoenix.HTML.html_escape(part) |> Phoenix.HTML.safe_to_string(), "</code>"]

      {part, _index} ->
        Phoenix.HTML.html_escape(part) |> Phoenix.HTML.safe_to_string()
    end)
    |> IO.iodata_to_binary()
    |> Phoenix.HTML.raw()
  end

  @doc "The same task label in both block browsers."
  def title("blocks/application/flow_builder"), do: "Flow Builder"
  def title("blocks/application/record_workbench"), do: "Bulk Record Actions"
  def title("blocks/chat/small_room"), do: "Chat with Attachments and Retry"

  def title(path),
    do: path |> Path.basename() |> String.replace("_", " ") |> String.capitalize()

  # Story docs come from the package's own @doc text, rendered to HTML by Storybook.
  defp doc(story) do
    case function_exported?(story, :doc, 0) && story.doc() do
      %{header: header} when is_binary(header) -> Phoenix.HTML.raw(header)
      text when is_binary(text) -> text
      _other -> nil
    end
  end

  @doc "Renders one recipe with Preview, Source, Host events, and Install tabs."
  attr(:recipe, :map, required: true)
  attr(:theme, :string, default: nil)

  def recipe(assigns) do
    ~H"""
    <section
      class="jidoka-recipe"
      id={"recipe-" <> @recipe.id}
      aria-labelledby={"recipe-" <> @recipe.id <> "-title"}
    >
      <header class="jidoka-recipe__head">
        <div>
          <h2 id={"recipe-" <> @recipe.id <> "-title"}>{@recipe.name}</h2>
          <p>
            <span :if={@recipe[:module]}><code>{@recipe.module}.{@recipe.function}/1</code></span>
            <span :if={@recipe.hooks != []}>Hooks: {Enum.join(@recipe.hooks, ", ")}</span>
          </p>
          <div :if={@recipe.doc} class="jidoka-recipe__doc">{@recipe.doc}</div>
        </div>
        <Jidoka.UI.Content.copy_button
          :if={@recipe[:copy]}
          id={"recipe-" <> @recipe.id <> "-copy"}
          text={@recipe.copy}
          label={if @recipe.kind == :component, do: "Copy HEEx", else: "Copy source"}
        />
      </header>
      <Tabs.tabs id={"recipe-" <> @recipe.id <> "-tabs"} default_value="preview">
        <:tab value="preview">Preview</:tab>
        <:tab value="source">{if @recipe.kind == :component, do: "HEEx", else: "Source"}</:tab>
        <:tab value="events">Host events</:tab>
        <:tab value="install">Install</:tab>
        <:panel value="preview">
          <iframe
            class="jidoka-recipe__frame"
            title={@recipe.name <> " preview"}
            loading="lazy"
            src={preview_src(@recipe, @theme)}
          ></iframe>
          <Jidoka.UI.Navigation.link patch={"/storybook/" <> @recipe.path}>Open the story</Jidoka.UI.Navigation.link>
        </:panel>
        <:panel value="source">
          <p :if={@recipe[:error]}>Source is not available: {@recipe.error}</p>
          {@recipe[:code]}
        </:panel>
        <:panel value="events">
          <p :if={@recipe.events == []}>This block sends no host events in its story.</p>
          <Jidoka.UI.Table.table :if={@recipe.events != []} label={@recipe.name <> " host events"}>
            <thead>
              <tr>
                <th scope="col">Event</th><th scope="col">Sent by</th><th scope="col">Values</th>
              </tr>
            </thead>
            <tbody>
              <tr :for={event <- @recipe.events}>
                <th scope="row"><code>{event.name}</code></th>
                <td><code>{event.trigger}</code></td>
                <td>
                  <span :if={event.doc}>{code_spans(event.doc)}</span>
                  <span :if={!event.doc && event.values != []}>
                    <code>{"%{" <> Enum.map_join(event.values, ", ", &~s("#{&1}" => _)) <> "}"}</code>
                  </span>
                  <span :if={
                    !event.doc && event.values == [] && event.trigger in ~w(phx-submit phx-change)
                  }>Form params</span>
                  <span :if={
                    !event.doc && event.values == [] && event.trigger not in ~w(phx-submit phx-change)
                  }>No values. See the story for the payload.</span>
                </td>
              </tr>
            </tbody>
          </Jidoka.UI.Table.table>
        </:panel>
        <:panel value="install">
          {CodeRenderer.render_code_block(install(@recipe), :text)}
        </:panel>
      </Tabs.tabs>
    </section>
    """
  end

  defp preview_src(recipe, theme) do
    query =
      [theme: theme, variation_id: recipe[:variation_id]]
      |> Enum.reject(fn {_key, value} -> is_nil(value) end)
      |> URI.encode_query()

    "/storybook/iframe/" <> recipe.path <> if(query == "", do: "", else: "?" <> query)
  end

  defp install(recipe) do
    usage =
      case recipe[:module] do
        nil ->
          "<UI.Theme.scope>\n  <%!-- Paste the block source here. --%>\n</UI.Theme.scope>"

        module ->
          "<UI.Theme.scope>\n  <#{String.replace(module, "Jidoka.UI.", "UI.")}.#{recipe.function} ... />\n</UI.Theme.scope>"
      end

    """
    # mix.exs
    {:jidoka_ui, github: "agentjido/jidoka_ui", tag: "v#{Application.spec(:jidoka_ui, :vsn)}"}

    # assets/css/app.css
    @import "../../deps/jidoka_ui/priv/static/jidoka_ui.css";

    # assets/js/app.js
    import { hooks as jidokaHooks } from "../../deps/jidoka_ui/priv/static/jidoka_ui/hooks.js";
    const liveSocket = new LiveSocket("/live", Socket, { hooks: { ...jidokaHooks } });

    # Your LiveView
    alias Jidoka.UI, as: UI

    #{usage}
    """
  end
end
