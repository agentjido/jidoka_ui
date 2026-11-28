defmodule JidokaUIStorybook.ChatMessageStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.message/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :agent,
        attributes: %{
          author: "Release agent",
          initials: "RA",
          description: "Repository checks",
          time: "09:12"
        },
        slots: ["The checks passed. The release notes are ready to review."]
      },
      %Variation{
        id: :outgoing,
        attributes: %{author: "You", role: "self", state: "edited", time: "09:13"},
        slots: [
          "I will check the release notes now.",
          "<:receipt><Jidoka.UI.Chat.receipt state=\"read\" /></:receipt>"
        ]
      }
    ]
  end
end
