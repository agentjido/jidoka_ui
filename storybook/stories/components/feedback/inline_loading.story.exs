defmodule JidokaUIStorybook.Feedback.InlineLoadingStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.inline_loading/1
  def render_source, do: :function

  def variations do
    [%Variation{id: :checking, attributes: %{label: "Checking artifacts…"}}]
  end
end
