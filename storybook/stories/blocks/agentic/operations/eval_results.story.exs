defmodule JidokaUIStorybook.Agentic.Operations.EvalResultsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Operations.eval_results/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "O5. Pass rate against the baseline, regressions, and a trace link for each failed case.",
        attributes: %{
          id: "eval",
          suite: "Release notes, 6 cases",
          baseline_rate: 0.83,
          on_show: "show_cases",
          cases: [
            %{id: "c1", name: "Dates match the changelog", state: "pass", score: "1.00"},
            %{
              id: "c2",
              name: "Cites every source",
              state: "regressed",
              score: "0.40",
              trace_href: "#trace-c2"
            },
            %{id: "c3", name: "No internal names", state: "pass", score: "1.00"},
            %{
              id: "c4",
              name: "Version format",
              state: "fail",
              score: "0.00",
              trace_href: "#trace-c4"
            },
            %{
              id: "c5",
              name: "Tone check",
              state: "flaky",
              score: "0.70",
              trace_href: "#trace-c5"
            },
            %{id: "c6", name: "Length limit", state: "pass", score: "1.00"}
          ]
        }
      }
    ]
  end
end
