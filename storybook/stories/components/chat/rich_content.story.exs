defmodule JidokaUIStorybook.ChatRichContentStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.rich_content/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :formatted_message,
        slots: [
          "<p>The release is <strong>ready for review</strong>.</p><ul><li>CI passed.</li><li>The notes are complete.</li></ul>"
        ]
      }
    ]
  end
end
