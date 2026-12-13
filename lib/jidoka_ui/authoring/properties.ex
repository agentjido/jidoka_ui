defmodule Jidoka.UI.Authoring.Properties do
  @moduledoc false

  # Keep generation constraints out of the persisted Catalog document.
  # A host can narrow each component property to a list of JSON pointers.
  @pointer "^(/([^~/]|~[01])*)+$"

  def schema(document, component, bindings) do
    document |> Map.delete("$schema") |> walk(component, [], bindings)
  end

  def valid_template?(document, node) do
    with {:ok, compiled} <- JSV.build(schema(document, node.component, :portable)) do
      JSV.valid?(node.props, compiled)
    else
      _ -> false
    end
  end

  defp walk(schema, component, path, bindings) do
    literal = children(schema, component, path, bindings)

    case paths(bindings, component, path) do
      nil ->
        literal

      {:only, constraint} ->
        pointer(constraint)

      constraint ->
        %{"anyOf" => [literal, pointer(constraint)]}
    end
  end

  defp pointer(constraint) do
    %{
      "type" => "object",
      "additionalProperties" => false,
      "required" => ["$path"],
      "properties" => %{"$path" => constraint}
    }
  end

  defp children(%{"properties" => props} = schema, component, path, bindings) do
    properties =
      Map.new(props, fn {key, value} ->
        {key, walk(value, component, path ++ [key], bindings)}
      end)

    required = Enum.reject(Map.get(schema, "required", []), &match?(%{"default" => _}, props[&1]))

    schema
    |> Map.put("additionalProperties", false)
    |> Map.put("properties", properties)
    |> Map.put("required", required)
  end

  defp children(%{"items" => items} = schema, component, path, bindings),
    do: Map.put(schema, "items", walk(items, component, path ++ [:item], bindings))

  defp children(schema, _, _, _), do: schema

  defp paths(_, _, []), do: nil
  defp paths(:portable, _, _), do: %{"type" => "string", "pattern" => "^$|" <> @pointer}
  defp paths(:any, _, _), do: %{"type" => "string", "pattern" => @pointer}

  defp paths(allowed, component, path) when is_map(allowed) do
    case Map.get(allowed, {component, path}, []) do
      [] -> nil
      {:only, paths} -> {:only, %{"type" => "string", "pattern" => @pointer, "enum" => paths}}
      paths -> %{"type" => "string", "pattern" => @pointer, "enum" => paths}
    end
  end
end
