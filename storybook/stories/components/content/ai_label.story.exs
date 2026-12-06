defmodule JidokaUIStorybook.AILabelStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.ai_label/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :default, attributes: %{}},
      %Variation{
        id: :generated_field,
        description: "Put the label next to a field that an agent filled.",
        attributes: %{description: "Summary written by an agent"}
      }
    ]
  end
end
