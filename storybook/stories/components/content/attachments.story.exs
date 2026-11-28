defmodule JidokaUIStorybook.AttachmentsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.attachments/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :file_list,
        slots: [
          "<:item name=\"inventory.csv\" detail=\"4 KB\" />",
          "<:item name=\"audit.log\" detail=\"9 KB\" href=\"/storybook/templates/evidence_content\" />"
        ]
      }
    ]
  end
end
