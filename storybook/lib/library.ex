defmodule JidokaUIStorybook.Library do
  @moduledoc false
  alias Jidoka.UI.Recipes
  alias JidokaUIStorybook.{Catalog, ComponentRegistry, Recipe}
  alias JidokaUIStorybook.Demo.Samples

  @recipes (for mod <- Recipes.all() do
              key = mod |> Module.split() |> List.last() |> Macro.underscore()
              path = Path.expand("../../lib/jidoka_ui/recipes/#{key}.ex", __DIR__)
              @external_resource path
              %{
                id: mod.definition().name,
                module: mod,
                label:
                  Phoenix.Naming.humanize(key)
                  |> String.split()
                  |> Enum.map_join(" ", &String.capitalize/1),
                family: "Recipes",
                status: "Spark DSL",
                source: File.read!(path),
                kind: :recipe,
                path: nil,
                description: "",
                events: ""
              }
            end)

  def recipes, do: @recipes

  # Only link literal HEEx calls that have a public component entry.
  def component_names, do: MapSet.new(ComponentRegistry.entries(), & &1.name)

  def parts(heex, names) do
    for [_, name] <- Regex.scan(~r/<(?:Jidoka\.UI\.|UI\.)?([A-Z]\w*\.\w+)\b/, heex),
        MapSet.member?(names, name),
        uniq: true,
        do: name
  end

  def entries(:components) do
    for row <- ComponentRegistry.entries() do
      Map.merge(row, %{
        id: row.name,
        label: Phoenix.Naming.humanize(row.function),
        kind: :component
      })
    end
  end

  def entries(:blocks) do
    stories =
      for path <- Recipe.paths() -- ["blocks/recipes"] do
        folder = path |> Path.dirname() |> Path.basename()

        %{
          id: path,
          label: Phoenix.Naming.humanize(Path.basename(path)),
          family: Phoenix.Naming.humanize(folder),
          status: "HEEx",
          kind: :block,
          path: "/" <> path,
          events: "",
          description: ""
        }
      end

    @recipes ++ Enum.sort_by(stories, &{&1.family, &1.label})
  end

  def filter(entries, %{q: q, family: family, status: status}) do
    terms = normalize(q) |> String.split()

    Enum.filter(entries, fn row ->
      (family == "" or row.family == family) and (status == "" or row.status == status) and
        (terms == [] or match_terms?(row, terms))
    end)
  end

  def selection([first | _] = matches, query, current) do
    key = query |> String.trim() |> normalize()

    Enum.find(matches, &(normalize(&1.id) == key)) ||
      Enum.find(matches, &(normalize(&1.label) == key)) ||
      Enum.find(matches, first, &(&1.id == current))
  end

  defp match_terms?(row, terms) do
    text =
      normalize(
        Enum.join([row.id, row.label, row.family, row.description, row.events, row.status], " ")
      )

    Enum.all?(terms, &String.contains?(text, &1))
  end

  defp normalize(value), do: value |> String.downcase() |> String.replace(~r/[._\/-]/, " ")

  # Paths and variation IDs always come from the local catalog.
  def story(row, requested \\ nil) do
    path = String.trim_leading(row.path, "/")
    {:ok, story} = Catalog.load_story(path)

    case story.storybook_type() do
      :component ->
        variations = Function.capture(story, :variations, 0).()
        selected = Enum.find(variations, hd(variations), &(to_string(&1.id) == requested))

        %{
          variation: to_string(selected.id),
          variations: Enum.map(variations, &to_string(&1.id)),
          heex: qualified_heex(story, selected),
          sample: false
        }

      :example ->
        sample = Samples.source(Map.get(row, :name))
        host = File.read!(Path.expand("../stories/#{path}.story.exs", __DIR__))

        %{
          variation: nil,
          variations: [],
          heex: sample || template(host),
          host: host,
          sample: sample != nil
        }
    end
  end

  # Storybook assumes the function is imported. Show the module so the
  # snippet can also be used by a host with its own button or input.
  defp qualified_heex(story, variation) do
    info = Function.info(Function.capture(story, :function, 0).())
    function = to_string(info[:name])
    tag = ~r/<(\/?)\.#{Regex.escape(function)}(?=[\s>\/])/

    String.replace(
      Recipe.heex(story, variation),
      tag,
      "<\\1#{inspect(info[:module])}.#{function}"
    )
  end

  defp template(host) do
    # Read the story's literal ~H template without evaluating the source.
    {_, code} =
      Macro.prewalk(Code.string_to_quoted!(host), nil, fn
        {:sigil_H, _, [{:<<>>, _, [html]}, _]} = node, nil -> {node, String.trim(html)}
        node, found -> {node, found}
      end)

    code
  end

  def frame(row, view, theme, mode, compact) do
    params = [
      theme: theme,
      color_mode: mode,
      component_review: "preview",
      density: if(compact, do: "compact"),
      variation_id: view.variation
    ]

    query = params |> Enum.reject(&is_nil(elem(&1, 1))) |> URI.encode_query()
    "/storybook/iframe" <> row.path <> "?" <> query
  end
end
