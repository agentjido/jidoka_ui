defmodule Jidoka.UI.Tokens.Stylesheet do
  @moduledoc """
  Reads the Jidoka UI color tokens from the package stylesheet.

  The reader collects the custom properties of the base token blocks and of
  each palette block, applies them in cascade order, and resolves `var()`
  references. Use `resolve/4` to get one token as a literal color.
  """

  alias Jidoka.UI.Tokens.Color

  @type variables :: %{String.t() => String.t()}
  @typedoc "CSS custom properties grouped by palette name."
  @type palettes :: %{String.t() => variables()}
  @type selector :: :base | :other | {:palette, String.t()} | {:surfaces, [String.t()]}

  @external_resource Path.expand("../../../priv/tokens/source.json", __DIR__)
  @palettes @external_resource |> File.read!() |> Jason.decode!() |> Map.fetch!("palettes")
  unless @palettes == Enum.uniq(@palettes) and "standard" in @palettes and
           Enum.all?(@palettes, &Regex.match?(~r/\A[a-z]+(?:-[a-z]+)*\z/, &1)) do
    raise ArgumentError, "Expected unique palette names including standard"
  end

  @surface_palettes ~w(standard colorblind)

  @doc "The palette names, in Theme scope order."
  @spec palettes() :: [String.t()]
  def palettes, do: @palettes

  @doc "The default stylesheet path."
  @spec default_path() :: Path.t()
  def default_path,
    do: Application.app_dir(:jidoka_ui, "priv/static/jidoka_ui.css") |> existing_or_source()

  defp existing_or_source(path) do
    if File.exists?(path),
      do: path,
      else: Path.expand("../../../priv/static/jidoka_ui.css", __DIR__)
  end

  @doc "Reads the stylesheet and its local `@import` files as one text."
  @spec read(Path.t()) :: String.t()
  def read(path \\ default_path()) do
    text = File.read!(path)
    dir = Path.dirname(path)

    imports =
      Regex.scan(~r/@import\s+"\.\/([^"]+)";/, text, capture: :all_but_first)
      |> List.flatten()
      |> Enum.map(&File.read!(Path.join(dir, &1)))

    Enum.join(imports ++ [text], "\n")
  end

  @doc "Returns the top-level rules as `{selector, body}` pairs. Comments are removed."
  @spec rules(String.t()) :: [{String.t(), String.t()}]
  def rules(css) do
    css
    |> String.replace(~r{/\*.*?\*/}s, "")
    |> scan(0, "", "", [])
  end

  defp scan(<<>>, _depth, _selector, _body, acc), do: Enum.reverse(acc)

  defp scan(<<"{", rest::binary>>, 0, selector, _body, acc),
    do: scan(rest, 1, selector, "", acc)

  defp scan(<<"{", rest::binary>>, depth, selector, body, acc),
    do: scan(rest, depth + 1, selector, body <> "{", acc)

  defp scan(<<"}", rest::binary>>, 1, selector, body, acc),
    do: scan(rest, 0, "", "", [{String.trim(selector), body} | acc])

  defp scan(<<"}", rest::binary>>, depth, selector, body, acc),
    do: scan(rest, depth - 1, selector, body <> "}", acc)

  defp scan(<<";", rest::binary>>, 0, _selector, body, acc), do: scan(rest, 0, "", body, acc)

  defp scan(<<c::utf8, rest::binary>>, 0, selector, body, acc),
    do: scan(rest, 0, selector <> <<c::utf8>>, body, acc)

  defp scan(<<c::utf8, rest::binary>>, depth, selector, body, acc),
    do: scan(rest, depth, selector, body <> <<c::utf8>>, acc)

  @doc "Returns the custom property declarations of a rule body, without nested blocks."
  @spec declarations(String.t()) :: [{String.t(), String.t()}]
  def declarations(body) do
    flat = strip_nested(body)

    Regex.scan(~r/(--jidoka-[a-z0-9-]+)\s*:\s*([^;]+);/s, flat, capture: :all_but_first)
    |> Enum.map(fn [name, value] ->
      {name, value |> String.replace(~r/\s+/, " ") |> String.trim()}
    end)
  end

  defp strip_nested(body) do
    stripped = Regex.replace(~r/[^;{}]*\{[^{}]*\}/s, body, "")
    if stripped == body, do: body, else: strip_nested(stripped)
  end

  @doc "Classifies a selector as `:base`, `{:surfaces, palettes}`, `{:palette, name}`, or `:other`."
  @spec classify(String.t()) :: selector()
  def classify(selector) do
    selector = String.replace(selector, ~r/\s+/, " ")

    cond do
      selector in [".jidoka-ui", ":where(:root), .jidoka-ui"] ->
        :base

      String.contains?(selector, ":not([data-jidoka-palette])") ->
        {:surfaces, @surface_palettes}

      match =
          Regex.run(
            ~r/^(?::root\.jidoka-palette-[a-z-]+, )?\.jidoka-ui\[data-jidoka-palette="([a-z-]+)"\]$/,
            selector
          ) ->
        {:palette, Enum.at(match, 1)}

      true ->
        :other
    end
  end

  @doc "Returns the merged custom properties for each palette."
  @spec tokens(String.t()) :: palettes()
  def tokens(css \\ read()) do
    rules = for {selector, body} <- rules(css), do: {classify(selector), declarations(body)}

    base = for {:base, decls} <- rules, decl <- decls, into: %{}, do: decl

    Map.new(@palettes, fn palette ->
      surfaces =
        for {{:surfaces, names}, decls} <- rules,
            palette in names,
            decl <- decls,
            into: %{},
            do: decl

      own = for {{:palette, ^palette}, decls} <- rules, decl <- decls, into: %{}, do: decl
      {palette, base |> Map.merge(surfaces) |> Map.merge(own)}
    end)
  end

  @doc "Substitutes every `var()` reference in a value."
  @spec substitute(String.t(), variables(), non_neg_integer()) :: String.t()
  def substitute(value, vars, depth \\ 0) do
    if depth > 20, do: raise(ArgumentError, "var() cycle in #{value}")

    case Regex.run(~r/var\((--[a-z0-9-]+)(?:\s*,\s*([^()]*))?\)/, value, return: :index) do
      nil ->
        value

      [{start, len}, {ns, nl} | fallback] ->
        name = binary_part(value, ns, nl)

        replacement =
          case {Map.fetch(vars, name), fallback} do
            {{:ok, v}, _} -> v
            {:error, [{fs, fl}]} -> binary_part(value, fs, fl)
            {:error, _} -> raise ArgumentError, "unknown token #{name}"
          end

        new =
          binary_part(value, 0, start) <>
            replacement <> binary_part(value, start + len, byte_size(value) - start - len)

        substitute(new, vars, depth + 1)
    end
  end

  @doc "Resolves one token to a color for a palette and mode."
  @spec resolve(palettes(), String.t(), String.t(), :light | :dark) :: Color.t()
  def resolve(tokens, palette, name, mode) do
    vars = Map.fetch!(tokens, palette)
    value = vars |> Map.fetch!(name) |> substitute(vars)

    case Color.eval(value, mode) do
      {:ok, color} -> color
      :error -> raise ArgumentError, "cannot evaluate #{name}: #{value}"
    end
  end
end
