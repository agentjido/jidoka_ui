defmodule JidokaUIStorybook.StatusIndicatorStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.status_indicator/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :current, attributes: %{state: "current"}},
      %Variation{id: :stale, attributes: %{state: "stale"}},
      %Variation{id: :unknown, attributes: %{state: "unknown"}},
      %Variation{id: :incomplete, attributes: %{state: "incomplete"}},
      %Variation{id: :failed, attributes: %{state: "failed", label: "Scan failed"}}
    ]
  end
end
