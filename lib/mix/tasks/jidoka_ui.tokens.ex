defmodule Mix.Tasks.JidokaUi.Tokens do
  @shortdoc "Writes the token CSS, JSON, and page from the token source"
  @moduledoc """
  Writes `tokens.css`, `tokens.json`, and the design token page from
  `priv/tokens/source.json`.

      mix jidoka_ui.tokens          # write the outputs
      mix jidoka_ui.tokens --check  # exit 1 if an output is out of date
      mix jidoka_ui.tokens --bootstrap  # create the source from jidoka_ui.css

  Pass `--root DIR` to read and write the files under `DIR` instead of the
  current directory.
  """
  use Mix.Task

  alias Jidoka.UI.Tokens.{Source, Stylesheet}

  @impl true
  def run(args) do
    {opts, _rest} =
      OptionParser.parse!(args, strict: [root: :string, bootstrap: :boolean, check: :boolean])

    dir = opts[:root] || File.cwd!()
    paths = Source.paths(dir)
    # Without --root, Source.load/0 falls back to the source shipped with the package.
    load = fn -> if opts[:root], do: Source.load(paths.source), else: Source.load() end

    cond do
      opts[:bootstrap] ->
        source =
          dir
          |> Path.join("priv/static/jidoka_ui.css")
          |> Stylesheet.read()
          |> Source.bootstrap()

        File.mkdir_p!(Path.dirname(paths.source))
        File.write!(paths.source, Jason.encode!(source, pretty: true) <> "\n")
        Mix.shell().info("Wrote #{paths.source}")

      opts[:check] ->
        stale =
          for {path, content} <- Source.outputs(load.(), dir),
              File.read(path) != {:ok, content},
              do: path

        if stale == [] do
          Mix.shell().info("Token outputs are current.")
        else
          Mix.shell().error("Out of date: #{Enum.join(stale, ", ")}. Run mix jidoka_ui.tokens.")
          exit({:shutdown, 1})
        end

      true ->
        for {path, content} <- Source.outputs(load.(), dir) do
          File.mkdir_p!(Path.dirname(path))
          File.write!(path, content)
          Mix.shell().info("Wrote #{Path.relative_to_cwd(path)}")
        end
    end
  end
end
