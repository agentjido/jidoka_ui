defmodule Mix.Tasks.JidokaUi.Scores do
  @shortdoc "Prints the scores that a Mix task can measure"
  @moduledoc """
  Prints the measurable hill-climb scores: contrast failures, raw colors,
  and CSS and JS weight. Keyboard and density scores come from the browser
  runner in `scripts/contracts/run.mjs`. Screen reader, host fit, and agent
  clarity need a person.

      mix jidoka_ui.scores
  """
  use Mix.Task

  alias Jidoka.UI.Tokens.{Contrast, Lint, Stylesheet}

  @impl true
  def run(_args) do
    css_path = Path.expand("priv/static/jidoka_ui.css")
    results = css_path |> Stylesheet.read() |> Stylesheet.tokens() |> Contrast.check()

    Mix.shell().info("""
    Contrast: #{length(Contrast.failures(results))} gating failures in #{length(results)} pairs
    Consistency: #{length(Lint.scan(Lint.default_paths()))} raw colors outside token blocks
    Weight: CSS #{css_bytes(css_path)} bytes, JS #{js_bytes()} bytes (unminified, per page)
    """)
  end

  defp css_bytes(path) do
    text = File.read!(path)
    dir = Path.dirname(path)

    imports =
      Regex.scan(~r/@import\s+"\.\/([^"]+)";/, text, capture: :all_but_first)
      |> List.flatten()
      |> Enum.map(&File.stat!(Path.join(dir, &1)).size)

    byte_size(text) + Enum.sum(imports)
  end

  defp js_bytes do
    Path.wildcard("priv/static/jidoka_ui/**/*.js")
    |> Enum.reject(&String.contains?(&1, "/vendor/"))
    |> Enum.map(&File.stat!(&1).size)
    |> Enum.sum()
  end
end
