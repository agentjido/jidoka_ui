defmodule JidokaUIStorybook.Agentic.Oversight.FeedbackStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.feedback/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :not_helpful,
        description: "H7. Rate output, give a reason, and correct it.",
        attributes: %{id: "fb-1", rating: "down", on_rate: "rate", on_submit: "send_feedback"}
      }
    ]
  end
end
