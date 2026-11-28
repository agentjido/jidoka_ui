defmodule JidokaUIStorybook.ChatReplyContextStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.reply_context/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :reply,
        attributes: %{label: "Replying to Morgan", preview: "The last check passed."}
      },
      %Variation{
        id: :linked,
        attributes: %{
          label: "Replying to the release agent",
          preview: "Review the notes before publishing.",
          href: "/storybook/templates/evidence_content"
        }
      }
    ]
  end
end
