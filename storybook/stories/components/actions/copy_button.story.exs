defmodule JidokaUIStorybook.CopyButtonStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.copy_button/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :reference, attributes: %{text: "ci-run-42", label: "Copy reference"}},
      %Variation{
        id: :multiline,
        attributes: %{text: "Read inventory.\nReview the result.", label: "Copy instructions"}
      }
    ]
  end
end
