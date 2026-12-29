# The project's own design-system gates, kept as required Plumbline checks.

defmodule Jidoka.UI.Plumbline.Tokens do
  @moduledoc false
  @behaviour Plumbline.Plugin
  alias Plumbline.{Check, Command}

  @impl true
  def check, do: Check.new!(:required, "tokens", equals: 0)

  @impl true
  def command, do: Command.mix(~w(jidoka_ui.tokens --check))
end

defmodule Jidoka.UI.Plumbline.Contrast do
  @moduledoc false
  @behaviour Plumbline.Plugin
  alias Plumbline.{Check, Command}

  @impl true
  def check, do: Check.new!(:required, "contrast", equals: 0)

  @impl true
  def command, do: Command.mix(~w(jidoka_ui.contrast))
end

defmodule Jidoka.UI.Plumbline.RawColors do
  @moduledoc false
  @behaviour Plumbline.Plugin
  alias Plumbline.{Check, Command, Execution, Runner}

  @impl true
  def check, do: Check.new!(:required, "raw_colors", equals: 0)

  @impl true
  def command, do: Command.mix(~w(jidoka_ui.lint_colors --verbose))

  # The task always exits 0, so read the count from its last line.
  @impl true
  def observe([key], opts) do
    [{_, run}] = Runner.run([{key, command()}], opts[:env], opts[:command])
    evidence = Map.put(Execution.evidence(run), :exit_code, run.exit_code)

    case {run.exit_code, Regex.run(~r/Raw colors outside token blocks: (\d+)/, run.output)} do
      {0, [_, count]} ->
        {%{key => String.to_integer(count)}, evidence: %{key => evidence}}

      _ ->
        {%{},
         errors: %{key => run.error || "Run mix jidoka_ui.lint_colors and read its count."},
         evidence: %{key => evidence}}
    end
  end

  @impl true
  def recommend(%{status: :unknown}), do: "Run mix jidoka_ui.lint_colors --verbose."

  def recommend(_),
    do: "Move each raw color listed by mix jidoka_ui.lint_colors --verbose into a token."
end

# The Jido standard, with the floors this project already enforced under
# Plumbline 0.7: 91% coverage, full Doctor coverage and the curated Credo rules.
[
  {:jido, coverage: 91, docs: 100, specs: 100},
  :plumbline_credo,
  {:behavior, requirements: ["definition.topology", "surface.topology"]},
  {:test_suite,
   topology: [
     file: "test/plumbline/behavior/topology_test.exs",
     scenarios: %{"shared" => 2, "cycle" => 2, "unreachable" => 2, "missing" => 2}
   ]},
  Jidoka.UI.Plumbline.Tokens,
  Jidoka.UI.Plumbline.Contrast,
  Jidoka.UI.Plumbline.RawColors
]
