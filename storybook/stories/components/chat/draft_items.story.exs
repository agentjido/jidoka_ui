defmodule JidokaUIStorybook.ChatDraftItemsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.draft_items/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :file_and_mention,
        slots: [
          "<:item label=\"release-notes.md\" on_remove={JS.dispatch(\"jidoka:preview-remove\")}></:item>",
          "<:item label=\"@release-agent\"></:item>"
        ]
      }
    ]
  end
end
