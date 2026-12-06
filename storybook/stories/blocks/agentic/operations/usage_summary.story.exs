defmodule JidokaUIStorybook.Agentic.Operations.UsageSummaryStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Operations.usage_summary/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "O1. Totals, a cost chart, and a table of tokens, cost, latency, and errors for each agent or model.",
        attributes: %{
          id: "usage",
          period: "Last 7 days",
          rows: [
            %{
              name: "Release agent",
              tokens: 1_240_000,
              cost: 18.6,
              p50_ms: 820,
              p95_ms: 2400,
              errors: 2,
              runs: 140
            },
            %{
              name: "Researcher",
              tokens: 3_100_000,
              cost: 41.25,
              p50_ms: 1300,
              p95_ms: 5100,
              errors: 0,
              runs: 88
            },
            %{
              name: "Writer",
              tokens: 640_000,
              cost: 6.1,
              p50_ms: 650,
              p95_ms: 1700,
              errors: 5,
              runs: 62
            }
          ]
        }
      }
    ]
  end
end
