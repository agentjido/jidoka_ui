defmodule Mix.Tasks.JidokaUi.Contrast do
  @shortdoc "Checks token contrast in every palette and mode"
  @moduledoc """
  Checks the contrast of the Jidoka UI token pairs in every palette and mode.

      mix jidoka_ui.contrast            # prints a summary and the failures
      mix jidoka_ui.contrast --markdown # prints one table per palette

  The task exits with status 1 when a gating pair fails.
  """
  use Mix.Task

  alias Jidoka.UI.Tokens.{Contrast, Stylesheet}

  @impl true
  def run(args) do
    path = Path.expand("priv/static/jidoka_ui.css")
    results = path |> Stylesheet.read() |> Stylesheet.tokens() |> Contrast.check()
    failures = Contrast.failures(results)

    if "--markdown" in args do
      Mix.shell().info(Contrast.to_markdown(results))
    end

    Mix.shell().info("Pairs checked: #{length(results)}. Gating failures: #{length(failures)}.")

    for f <- failures do
      Mix.shell().info(
        "FAIL #{f.palette} #{f.mode} #{f.foreground} on #{f.background}: #{f.ratio} < #{f.required}"
      )
    end

    if failures != [] and "--no-fail" not in args, do: exit({:shutdown, 1})
  end
end
