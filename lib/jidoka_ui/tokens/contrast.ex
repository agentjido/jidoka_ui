defmodule Jidoka.UI.Tokens.Contrast do
  @moduledoc """
  Checks the contrast of the token pairs in every palette and mode.

  Text pairs need 4.5:1. The high-contrast palette needs 7:1 for text.
  Control borders, focus rings, icons, and status colors on surfaces need
  3:1. Decorative separators (`--jidoka-border`) are reported but are not
  a pass condition, because WCAG 1.4.11 exempts borders that do not
  identify a control.
  """

  alias Jidoka.UI.Tokens.{Color, Stylesheet}

  @surfaces ~w(--jidoka-canvas --jidoka-work-plane --jidoka-well --jidoka-floating)

  @type kind :: :text | :ui | :decorative
  @type result :: %{
          palette: String.t(),
          mode: :light | :dark,
          kind: kind(),
          foreground: String.t(),
          background: String.t(),
          ratio: float(),
          required: float(),
          pass: boolean(),
          gating: boolean()
        }

  @doc "The checked pairs as `{kind, foreground, background}`."
  @spec pairs() :: [{kind(), String.t(), String.t()}]
  def pairs do
    text =
      for fg <- ~w(--jidoka-text --jidoka-muted), bg <- @surfaces, do: {:text, fg, bg}

    text ++
      [
        {:text, "--jidoka-accent-ink", "--jidoka-work-plane"},
        {:text, "--jidoka-accent-ink", "--jidoka-canvas"},
        {:text, "--jidoka-on-accent", "--jidoka-accent"},
        {:text, "--jidoka-on-accent", "--jidoka-accent-hover"},
        {:text, "--jidoka-on-accent", "--jidoka-danger-action"},
        {:text, "--jidoka-on-accent", "--jidoka-danger-action-hover"},
        {:text, "--jidoka-on-header", "--jidoka-header"},
        {:text, "--jidoka-on-header-muted", "--jidoka-header"},
        {:text, "--jidoka-text", "--jidoka-hover-surface"},
        {:text, "--jidoka-text", "--jidoka-selected-surface"},
        {:text, "--jidoka-muted", "--jidoka-selected-surface"},
        {:text, "--jidoka-accent-ink", "--jidoka-selected-surface"}
      ] ++
      for(
        fg <- ~w(--jidoka-info --jidoka-success --jidoka-warning --jidoka-danger),
        bg <- ~w(--jidoka-work-plane --jidoka-well),
        do: {:text, fg, bg}
      ) ++
      for(
        bg <- ~w(--jidoka-work-plane --jidoka-canvas --jidoka-well),
        do: {:ui, "--jidoka-control-border", bg}
      ) ++
      for(bg <- ~w(--jidoka-work-plane --jidoka-canvas), do: {:ui, "--jidoka-focus", bg}) ++
      [{:ui, "--jidoka-accent", "--jidoka-work-plane"}] ++
      for(
        fg <-
          ~w(--jidoka-object-agent --jidoka-object-artifact --jidoka-object-thread --jidoka-object-evidence),
        do: {:ui, fg, "--jidoka-work-plane"}
      ) ++
      for(bg <- ~w(--jidoka-work-plane --jidoka-canvas), do: {:decorative, "--jidoka-border", bg}) ++
      extra_pairs()
  end

  defp extra_pairs do
    for(
      fg <- ~w(--jidoka-surface-1 --jidoka-surface-2 --jidoka-surface-3 --jidoka-surface-4),
      do: {:text, "--jidoka-text", fg}
    ) ++
      for n <- 1..8, do: {:ui, "--jidoka-data-cat-#{n}", "--jidoka-work-plane"}
  end

  @doc "The required ratio for a pair kind in a palette."
  @spec required(kind(), String.t()) :: float()
  def required(:text, "high-contrast"), do: 7.0
  def required(:text, _palette), do: 4.5
  def required(:ui, _palette), do: 3.0
  def required(:decorative, _palette), do: 3.0

  @doc "Checks every pair. Returns a list of result maps."
  @spec check(Stylesheet.palettes()) :: [result()]
  def check(tokens \\ Stylesheet.tokens()) do
    builtins = Stylesheet.palettes()

    Enum.flat_map(builtins ++ Enum.sort(Map.keys(tokens) -- builtins), fn palette ->
      check_palette(palette, Map.fetch!(tokens, palette))
    end)
  end

  @doc "Checks a resolved palette against its base profile, including all required roles."
  @spec check_palette(String.t(), Stylesheet.variables(), String.t() | nil) :: [result()]
  def check_palette(palette, vars, profile \\ nil) do
    tokens = %{palette => vars}
    pairs = pairs()

    for {_, fg, bg} <- pairs, name <- [fg, bg], not Map.has_key?(vars, name) do
      raise ArgumentError, "Palette #{palette} lacks #{name}"
    end

    for mode <- [:light, :dark], {kind, fg, bg} <- pairs do
      plane = Stylesheet.resolve(tokens, palette, "--jidoka-work-plane", mode)
      back = tokens |> Stylesheet.resolve(palette, bg, mode) |> Color.over(plane)
      fore = tokens |> Stylesheet.resolve(palette, fg, mode) |> Color.over(back)
      ratio = Color.contrast(fore, back)
      need = required(kind, profile || palette)

      %{
        palette: palette,
        mode: mode,
        kind: kind,
        foreground: fg,
        background: bg,
        ratio: Float.round(ratio, 2),
        required: need,
        pass: ratio >= need,
        gating: kind != :decorative
      }
    end
  end

  @doc "Returns the gating failures."
  @spec failures([result()]) :: [result()]
  def failures(results), do: Enum.filter(results, &(&1.gating and not &1.pass))

  @doc "Formats one Markdown table for each palette."
  @spec to_markdown([result()]) :: String.t()
  def to_markdown(results) do
    results
    |> Enum.group_by(& &1.palette)
    |> Enum.sort_by(fn {palette, _} ->
      Enum.find_index(Stylesheet.palettes(), &(&1 == palette))
    end)
    |> Enum.map_join("\n", fn {palette, rows} ->
      fails = rows |> failures() |> length()

      header =
        "### #{palette} (#{fails} gating failures)\n\n| Mode | Kind | Foreground | Background | Ratio | Need | Result |\n| --- | --- | --- | --- | --- | --- | --- |\n"

      body =
        Enum.map_join(rows, "", fn r ->
          result = outcome(r)

          "| #{r.mode} | #{r.kind} | `#{short(r.foreground)}` | `#{short(r.background)}` | #{r.ratio} | #{r.required} | #{result} |\n"
        end)

      header <> body
    end)
  end

  defp outcome(%{pass: true}), do: "pass"
  defp outcome(%{gating: true}), do: "FAIL"
  defp outcome(_), do: "info"

  defp short("--jidoka-" <> name), do: name
end
