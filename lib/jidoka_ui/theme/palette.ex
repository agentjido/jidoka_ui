defmodule Jidoka.UI.Theme.Palette do
  @moduledoc false
  alias Jidoka.UI.Tokens.{Contrast, Source}

  @external_resource Path.expand("../../../priv/tokens/source.json", __DIR__)
  @presets @external_resource |> Source.load() |> Source.resolve()
  @roles ~w(accent accent-hover on-accent accent-ink focus)
  @limit 4096

  @doc "List the color roles that a host can override."
  @spec roles() :: [String.t()]
  def roles, do: @roles

  @doc "Read the editable roles for one preset and color mode."
  @spec colors(String.t(), String.t()) :: %{String.t() => String.t()}
  def colors(base, mode) do
    Map.new(@roles, fn role -> {role, @presets[base][mode]["--jidoka-" <> role]} end)
  end

  @doc "Validate a map or JSON document and check contrast in both modes."
  @spec validate(term()) :: {:ok, map()} | {:error, String.t()}
  def validate(json) when is_binary(json) and byte_size(json) <= @limit do
    with {:ok, %Jason.OrderedObject{} = object} <- Jason.decode(json, objects: :ordered_objects),
         {:ok, document} <- unique(object) do
      validate(document)
    else
      _ -> {:error, "Use a JSON object with unique keys."}
    end
  end

  def validate(
        %{"id" => id, "version" => 1, "base" => base, "light" => light, "dark" => dark} = doc
      )
      when map_size(doc) == 5 and is_map_key(@presets, base) and is_binary(id) and
             byte_size(id) in 1..48 do
    cond do
      Map.has_key?(@presets, id) or not Regex.match?(~r/\A[a-z][a-z0-9]*(?:-[a-z0-9]+)*\z/, id) ->
        {:error, "Give the copy a unique lowercase name. Use letters, digits and single hyphens."}

      not valid_colors?(light) or not valid_colors?(dark) ->
        {:error, "Use only supported color roles and six-digit hex colors such as #005F58."}

      true ->
        check_colors(doc)
    end
  end

  def validate(_),
    do:
      {:error,
       "Use a version 1 theme with an ID, a preset base and both modes. Limit JSON to 4096 bytes."}

  # Decode objects before converting them to maps. A map would hide a duplicate key.
  defp unique(%Jason.OrderedObject{values: fields}) do
    Enum.reduce_while(fields, {:ok, %{}}, fn {key, value}, {:ok, acc} ->
      with false <- Map.has_key?(acc, key),
           {:ok, decoded} <- unique(value) do
        {:cont, {:ok, Map.put(acc, key, decoded)}}
      else
        _ -> {:halt, :error}
      end
    end)
  end

  defp unique(value), do: {:ok, value}

  defp valid_colors?(colors) when is_map(colors) and map_size(colors) <= length(@roles) do
    Enum.all?(colors, fn {name, value} ->
      name in @roles and is_binary(value) and byte_size(value) == 7 and
        Regex.match?(~r/\A#[0-9a-fA-F]{6}\z/, value)
    end)
  end

  defp valid_colors?(_), do: false

  defp check_colors(%{"base" => base, "id" => id} = doc) do
    preset = Map.fetch!(@presets, base)

    vars =
      Map.new(preset["light"], fn {name, light} ->
        {name, pair(light, Map.fetch!(preset["dark"], name))}
      end)

    vars = Map.merge(vars, Map.new(overrides(doc)))

    case id |> Contrast.check_palette(vars, base) |> Contrast.failures() do
      [] ->
        {:ok, doc}

      [first | _] ->
        {:error,
         "#{first.mode} mode needs #{first.required}:1 for #{first.foreground} on #{first.background}. Current ratio is #{first.ratio}:1."}
    end
  end

  defp pair(light, dark), do: "light-dark(#{light},#{dark})"

  defp overrides(%{"base" => base, "light" => light, "dark" => dark}) do
    for role <- @roles, Map.has_key?(light, role) or Map.has_key?(dark, role) do
      name = "--jidoka-" <> role

      {name,
       pair(
         light[role] || @presets[base]["light"][name],
         dark[role] || @presets[base]["dark"][name]
       )}
    end
  end

  @doc "Build the CSS declarations for a validated palette."
  @spec declarations(map()) :: String.t()
  def declarations(doc) do
    Enum.map_join(overrides(doc), ";", fn {name, value} -> name <> ":" <> value end)
  end
end
