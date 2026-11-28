defmodule JidokaUIStorybook.ChatParticipantsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.participants/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :people_and_agents,
        attributes: %{title: "In this room"},
        slots: [
          "<:trigger>2 participants</:trigger>",
          "<:person name=\"Release agent\" initials=\"RA\" kind=\"agent\" description=\"Checks CI\" presence=\"Active\"></:person>",
          "<:person name=\"Morgan\" initials=\"M\" kind=\"person\" description=\"Maintainer\"></:person>"
        ]
      }
    ]
  end
end
