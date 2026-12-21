defmodule Jidoka.UI.Tokens.Lint do
  @moduledoc """
  Finds raw colors in component CSS.

  A raw color is a hex color, a color function such as `rgb()` or `hsl()`,
  or the keywords `white` and `black`. The base token blocks, the palette
  blocks, comments, and `url()` data are exempt. Component rules must use
  `var(--jidoka-*)` tokens.
  """

  alias Jidoka.UI.Tokens.Stylesheet

  @color ~r/#[0-9a-fA-F]{3,8}\b|\b(?:rgba?|hsla?|oklch|oklab|lab|lch|hwb)\(|(?<![\w-])(?:white|black)(?![\w-])/

  @doc "Returns `{file, line, text}` for each raw color in the given CSS files."
  @spec scan([Path.t()]) :: [{Path.t(), pos_integer(), String.t()}]
  def scan(paths) do
    Enum.flat_map(paths, fn path ->
      path |> File.read!() |> exempt() |> findings(Path.relative_to_cwd(path))
    end)
  end

  @doc "The default files: every CSS file in `priv/static`, except vendor files."
  @spec default_paths(Path.t()) :: [Path.t()]
  def default_paths(root \\ File.cwd!()) do
    Path.wildcard(Path.join(root, "priv/static/**/*.css"))
    |> Enum.reject(&String.contains?(&1, "/vendor/"))
    |> Enum.sort()
  end

  # Blanks exempt text but keeps line breaks, so line numbers stay correct.
  defp exempt(css) do
    css
    |> blank(~r{/\*.*?\*/}s)
    |> blank(~r/url\([^)]*\)/s)
    |> blank_token_blocks()
  end

  defp blank(text, regex),
    do: Regex.replace(regex, text, fn match -> String.replace(match, ~r/[^\n]/, " ") end)

  defp blank_token_blocks(css) do
    Regex.replace(~r/([^{};]*)\{([^{}]*)\}/, css, fn whole, selector, _body ->
      case Stylesheet.classify(selector |> String.trim() |> String.replace(~r/\s+/, " ")) do
        :other -> whole
        _token_block -> String.replace(whole, ~r/[^\n]/, " ")
      end
    end)
  end

  defp findings(text, file) do
    text
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Enum.flat_map(fn {line, n} ->
      for [match] <- Regex.scan(@color, line), do: {file, n, String.trim(match)}
    end)
  end
end
