defmodule JidokaUIStorybook.Library do
  @moduledoc false
  alias Jidoka.UI.Recipes
  alias JidokaUIStorybook.{Catalog, ComponentRegistry, Recipe}
  alias JidokaUIStorybook.Demo.Samples

  # Display names describe tasks. Existing deep links and saved definitions
  # still use the original IDs.
  @labels %{"record_workbench" => "Record Editor Workspace"}

  @families %{
    "chat" => "Chat",
    "record" => "Records",
    "review" => "Review",
    "inference" => "Inference"
  }
  @recipes (for mod <- Recipes.all() do
              key = mod |> Module.split() |> List.last() |> Macro.underscore()
              definition = mod.definition()
              id = definition.name

              # The only registrations come from the package's trusted list.
              # Reuse the same projection for the manual example and its source.
              nodes = Map.values(definition.nodes)

              [group] =
                for n <- nodes,
                    String.contains?(n.component, "."),
                    uniq: true,
                    do: hd(String.split(n.component, "."))

              description =
                case Code.fetch_docs(mod) do
                  {:docs_v1, _, _, _, %{"en" => text}, _, _} -> String.trim(text)
                  _ -> ""
                end

              path = Path.expand("../../lib/jidoka_ui/recipes/#{key}.ex", __DIR__)
              @external_resource path
              %{
                id: id,
                module: mod,
                label:
                  @labels[id] ||
                    Phoenix.Naming.humanize(key)
                    |> String.split()
                    |> Enum.map_join(" ", &String.capitalize/1),
                family: Map.fetch!(@families, group),
                group: group,
                type: :task,
                status: "Spark DSL",
                source: File.read!(path),
                kind: :recipe,
                path: nil,
                description: description,
                events:
                  Enum.map_join(definition.nodes, " ", fn {_, node} ->
                    Enum.join([node.component | Map.keys(node.events)], " ")
                  end)
              }
            end)

  def recipes, do: @recipes

  # Only link literal HEEx calls that have a public component entry.
  def component_names(components), do: MapSet.new(components, & &1.name)

  def parts(heex, names) do
    for [_, name] <- Regex.scan(~r/<(?:Jidoka\.UI\.|UI\.)?([A-Z]\w*\.\w+)\b/, heex),
        MapSet.member?(names, name),
        uniq: true,
        do: name
  end

  def entries(kind), do: entries(kind, ComponentRegistry.entries())

  def entries(:components, components) do
    for row <- components do
      Map.merge(row, %{
        id: row.name,
        label: Phoenix.Naming.humanize(row.function),
        kind: :component
      })
    end
  end

  def entries(:blocks, components) do
    by_path = Enum.group_by(components, & &1.path)

    stories =
      for path <- Recipe.paths() -- ["blocks/recipes"] do
        {:ok, story} = Catalog.load_story(path)
        {family, type} = classify(path, story.storybook_type())
        controls = Map.get(by_path, "/" <> path, [])

        description =
          case {story.storybook_type(), controls} do
            {:component, [row]} -> row.description
            _ -> String.replace(story.doc() || "", ~r/^[A-Z]\d+( and [A-Z]\d+)?\. /, "")
          end

        %{
          id: path,
          label: Recipe.title(path),
          family: family,
          status: "HEEx",
          type: type,
          kind: :block,
          path: "/" <> path,
          events: Enum.map_join(controls, " ", &(&1.name <> " " <> &1.events)),
          description: description
        }
      end

    # Keep the first task in each family ahead of its extended examples.
    (@recipes ++ Enum.sort_by(stories, & &1.label))
    |> Enum.sort_by(&{&1.family != "Chat", &1.family})
  end

  defp classify("blocks/components/" <> _, _), do: {"Patterns", :pattern}
  defp classify("blocks/application/inference_selector", _), do: {"Inference", :task}
  defp classify("blocks/application/chat_context", _), do: {"Chat", :task}
  defp classify("blocks/application/record_workbench", _), do: {"Records", :task}

  defp classify("blocks/application/" <> item, :component)
       when item in ~w(record_page field_form record_detail record_editor),
       do: {"Records", :control}

  defp classify("blocks/application/approval_panel", _), do: {"Review", :control}

  defp classify(path, kind) do
    family = path |> Path.dirname() |> Path.basename() |> Phoenix.Naming.humanize()
    {family, if(kind == :component, do: :control, else: :task)}
  end

  def filter([%{type: _} | _] = entries, %{q: "", family: "", status: ""}),
    do: Enum.filter(entries, &(&1.type == :task))

  def filter(entries, %{q: q, family: family, status: status}) do
    terms = normalize(q) |> String.split()

    Enum.filter(entries, fn row ->
      (family in ["", "*"] or row.family == family) and (status == "" or row.status == status) and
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

        info = Function.info(Function.capture(story, :function, 0).())
        component = info[:module].__components__()[info[:name]]

        name =
          String.replace_prefix(inspect(info[:module]), "Jidoka.UI.", "") <>
            "." <> to_string(info[:name])

        %{
          control: Map.put(component, :name, name),
          selected: selected,
          variation: to_string(selected.id),
          variations: Enum.map(variations, &to_string(&1.id)),
          heex: qualified_heex(story, selected, info),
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
          module: story,
          sample: sample != nil
        }
    end
  end

  # Storybook assumes the function is imported. Show the module so the
  # snippet can also be used by a host with its own button or input.
  defp qualified_heex(story, variation, info) do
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
