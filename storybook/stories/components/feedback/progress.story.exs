defmodule JidokaUIStorybook.ProgressStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.progress/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :measured,
        attributes: %{
          label: "Repositories scanned",
          value: 8,
          max: 12,
          value_text: "8 of 12 repositories"
        }
      },
      %Variation{id: :indeterminate, attributes: %{label: "Refreshing evidence"}}
    ]
  end
end
