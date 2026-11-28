defmodule JidokaUIStorybook.ChatTranscriptStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.transcript/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :recent_messages,
        attributes: %{label: "Release discussion", new_count: 2},
        slots: [
          "<:history><Jidoka.UI.Button.button variant=\"quiet\">Load older messages</Jidoka.UI.Button.button></:history>",
          "<Jidoka.UI.Chat.message id=\"preview-transcript-checks\" author=\"Release agent\" time=\"09:12\">The checks passed.</Jidoka.UI.Chat.message>",
          "<Jidoka.UI.Chat.message id=\"preview-transcript-notes\" author=\"You\" role=\"self\" time=\"09:13\">I will check the release notes.</Jidoka.UI.Chat.message>"
        ]
      },
      %Variation{
        id: :empty_conversation,
        attributes: %{label: "New conversation"},
        slots: [
          "<Jidoka.UI.Feedback.empty_state title=\"No messages yet\" description=\"Send a message to start the conversation.\" variant=\"inline\" />"
        ]
      }
    ]
  end
end
