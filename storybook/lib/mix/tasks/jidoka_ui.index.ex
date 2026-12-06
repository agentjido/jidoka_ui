defmodule Mix.Tasks.JidokaUi.Index do
  @shortdoc "Writes the agent-readable component index (T8)"
  @moduledoc """
  Writes `docs/reference/component-index.json` in the Jidoka UI root.

  Each entry has the component name, module, purpose, status, owner,
  attributes, slots, host events, and a HEEx example. The HEEx example and the
  event list come from the block recipe of the same function when one exists
  (`JidokaUIStorybook.Recipe`), so they match the stories.

      mix jidoka_ui.index          # write the file
      mix jidoka_ui.index --check  # fail if the file is out of date (examples excluded)
  """
  use Mix.Task

  alias Jidoka.UI.Catalog
  alias JidokaUIStorybook.Recipe

  @path Path.expand("../../../../docs/reference/component-index.json", __DIR__)

  @impl true
  def run(args) do
    Mix.Task.run("compile")
    index = build()
    json = Jason.encode!(index, pretty: true)

    if "--check" in args do
      # Story examples render map attributes in an unstable key order, so the
      # check compares everything except the example text.
      current = with {:ok, text} <- File.read(@path), {:ok, data} <- Jason.decode(text), do: data

      if strip(current) != strip(Jason.decode!(json)) do
        Mix.raise("#{Path.relative_to_cwd(@path)} is out of date. Run mix jidoka_ui.index.")
      end

      Mix.shell().info("Component index is current.")
    else
      File.write!(@path, json <> "\n")
      Mix.shell().info("Wrote #{Path.relative_to_cwd(@path)}")
    end
  end

  defp strip(%{"components" => components} = index),
    do: %{index | "components" => Enum.map(components, &Map.delete(&1, "example"))}

  defp strip(other), do: other

  @doc false
  def build do
    recipes = recipes()

    components =
      for module <- Catalog.modules(),
          {name, component} <- Enum.sort_by(module.__components__(), &elem(&1, 0)),
          not hidden?(module, name) do
        {status, owner} = Catalog.status(module)
        recipe = recipes[{inspect(module), name}]

        %{
          name: "#{inspect(module) |> String.replace_prefix("Jidoka.UI.", "")}.#{name}",
          module: inspect(module),
          function: to_string(name),
          purpose: purpose(module, name),
          status: status,
          owner: owner,
          attributes: Enum.map(component.attrs, &attr/1),
          slots: Enum.map(component.slots, &slot/1),
          events:
            component.attrs
            |> Enum.filter(&String.starts_with?(to_string(&1.name), "on_"))
            |> Enum.map(&%{attribute: to_string(&1.name), doc: &1.doc}),
          example: recipe && recipe.copy,
          story: recipe && recipe.path
        }
      end

    %{
      schema: "jidoka_ui.component_index/1",
      generated_by: "mix jidoka_ui.index",
      count: length(components),
      components: components
    }
  end

  defp recipes do
    for path <- Recipe.paths(),
        recipe = Recipe.build(path),
        recipe[:kind] == :component and recipe[:module],
        into: %{},
        do: {{recipe.module, recipe.function}, %{copy: String.trim(recipe.copy), path: path}}
  end

  defp hidden?(module, name) do
    case docs(module) do
      nil -> false
      entries -> Enum.any?(entries, &match?({{:function, ^name, 1}, _, _, :hidden, _}, &1))
    end
  end

  defp purpose(module, name) do
    with entries when is_list(entries) <- docs(module),
         {_, _, _, %{"en" => doc}, _} <-
           Enum.find(entries, &match?({{:function, ^name, 1}, _, _, _, _}, &1)) do
      doc |> String.split("\n\n") |> hd() |> String.replace("\n", " ") |> String.trim()
    else
      _ -> nil
    end
  end

  defp docs(module) do
    case Code.fetch_docs(module) do
      {:docs_v1, _, _, _, _, _, entries} -> entries
      _ -> nil
    end
  end

  defp attr(a) do
    %{
      name: to_string(a.name),
      type: inspect(a.type),
      required: a.required,
      default: a.opts |> Keyword.get(:default) |> json_value(),
      values: a.opts |> Keyword.get(:values) |> json_value(),
      doc: a.doc
    }
  end

  defp slot(s) do
    %{
      name: to_string(s.name),
      required: s.required,
      doc: s.doc,
      attributes:
        Enum.map(s.attrs, &%{name: to_string(&1.name), type: inspect(&1.type), doc: &1.doc})
    }
  end

  defp json_value(value) when is_function(value), do: inspect(value)
  defp json_value(value) when is_tuple(value), do: inspect(value)
  defp json_value(value) when is_list(value), do: Enum.map(value, &json_value/1)
  defp json_value(value), do: value
end
