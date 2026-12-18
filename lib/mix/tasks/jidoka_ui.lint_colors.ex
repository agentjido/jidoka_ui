defmodule Mix.Tasks.JidokaUi.LintColors do
  @shortdoc "Counts raw colors outside the token and palette blocks"
  @moduledoc """
  Counts raw colors in `priv/static` CSS outside the token and palette blocks.

      mix jidoka_ui.lint_colors           # prints the count for each file
      mix jidoka_ui.lint_colors --verbose # also prints each finding
  """
  use Mix.Task

  alias Jidoka.UI.Tokens.Lint

  @impl true
  def run(args) do
    shell = Mix.shell()
    findings = Lint.scan(Lint.default_paths())

    for {file, rows} <- Enum.group_by(findings, &elem(&1, 0)) |> Enum.sort() do
      shell.info("#{file}: #{length(rows)}")

      if "--verbose" in args, do: print_findings(shell, rows)
    end

    shell.info("Raw colors outside token blocks: #{length(findings)}")
  end

  defp print_findings(shell, rows) do
    for {_, line, match} <- rows, do: shell.info("  #{line}: #{match}")
  end
end
