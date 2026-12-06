defmodule Mix.Tasks.JidokaUi.Tokens do
  @shortdoc "Writes the token CSS, JSON, and page from the token source"
  @moduledoc """
  Writes `tokens.css`, `tokens.json`, and the design token page from
  `priv/tokens/source.json`.

      mix jidoka_ui.tokens          # write the outputs
      mix jidoka_ui.tokens --check  # exit 1 if an output is out of date
      mix jidoka_ui.tokens --bootstrap  # create the source from jidoka_ui.css
  """
  use Mix.Task

  alias Jidoka.UI.Tokens.{Source, Stylesheet}

  @impl true
  def run(args) do
    paths = Source.paths()

    cond do
      "--bootstrap" in args ->
        source =
          "priv/static/jidoka_ui.css" |> Path.expand() |> Stylesheet.read() |> Source.bootstrap()

        File.mkdir_p!(Path.dirname(paths.source))
        File.write!(paths.source, Jason.encode!(source, pretty: true) <> "\n")
        Mix.shell().info("Wrote #{paths.source}")

      "--check" in args ->
        stale =
          for {path, content} <- Source.outputs(Source.load()),
              File.read(path) != {:ok, content},
              do: path

        if stale == [] do
          Mix.shell().info("Token outputs are current.")
        else
          Mix.shell().error("Out of date: #{Enum.join(stale, ", ")}. Run mix jidoka_ui.tokens.")
          exit({:shutdown, 1})
        end

      true ->
        for {path, content} <- Source.outputs(Source.load()) do
          File.mkdir_p!(Path.dirname(path))
          File.write!(path, content)
          Mix.shell().info("Wrote #{Path.relative_to_cwd(path)}")
        end
    end
  end
end
