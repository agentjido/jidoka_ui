defmodule JidokaUIStorybook.Agentic.Runs.TraceWaterfallStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.trace_waterfall/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :trace,
        description: "B2. Nested spans with time bars, token counts, and cost.",
        attributes: %{
          id: "trace-42",
          selected: "s3",
          on_select: "select_span",
          spans: [
            %{
              id: "s1",
              name: "agent.run",
              depth: 0,
              start_ms: 0,
              duration_ms: 4200,
              tokens: "12,480",
              cost: "$0.041"
            },
            %{
              id: "s2",
              name: "llm.plan",
              depth: 1,
              start_ms: 40,
              duration_ms: 900,
              tokens: "3,102",
              cost: "$0.012"
            },
            %{id: "s3", name: "web.fetch", depth: 1, start_ms: 960, duration_ms: 1200},
            %{
              id: "s4",
              name: "llm.summarize",
              depth: 1,
              start_ms: 2200,
              duration_ms: 1600,
              tokens: "9,378",
              cost: "$0.029"
            },
            %{
              id: "s5",
              name: "release.verify",
              depth: 2,
              start_ms: 3850,
              duration_ms: 300,
              state: "failed"
            }
          ]
        }
      }
    ]
  end
end
