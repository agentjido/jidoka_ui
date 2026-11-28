defmodule JidokaUIStorybook.MessageStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.message/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :plain,
        attributes: %{author: "Maintainer", time: "09:14", datetime: "09:14"},
        slots: ["Check the failed jobs before closing the case."]
      },
      %Variation{
        id: :with_sources,
        attributes: %{author: "Release agent", time: "09:12", datetime: "09:12"},
        slots: [
          "One package needs review.",
          "<:sources><Jidoka.UI.Content.citation href=\"/storybook/templates/evidence_content\">Dependency scan output</Jidoka.UI.Content.citation></:sources>",
          "<:attachments><Jidoka.UI.Content.attachments><:item name=\"audit.log\" detail=\"Sample log\" /></Jidoka.UI.Content.attachments></:attachments>"
        ]
      }
    ]
  end
end
