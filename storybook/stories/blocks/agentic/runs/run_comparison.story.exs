defmodule JidokaUIStorybook.Agentic.Runs.RunComparisonStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Run.run_comparison/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :compare,
        description: "B9. Two runs side by side. Rows that differ say so in text.",
        attributes: %{
          id: "compare",
          left: %{
            label: "Run 41",
            steps: [
              %{key: "plan", title: "Plan", state: "complete", output: "4 steps"},
              %{key: "fetch", title: "Fetch", state: "complete"},
              %{key: "verify", title: "Verify", state: "failed", output: "Key A rejected"}
            ]
          },
          right: %{
            label: "Run 42",
            steps: [
              %{key: "plan", title: "Plan", state: "complete", output: "4 steps"},
              %{key: "fetch", title: "Fetch", state: "complete"},
              %{key: "verify", title: "Verify", state: "complete", output: "Key B accepted"},
              %{key: "publish", title: "Publish", state: "ready"}
            ]
          }
        }
      }
    ]
  end
end
