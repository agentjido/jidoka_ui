defmodule JidokaUIStorybook.ChatActivityStatusStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.activity_status/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :responding,
        slots: ["Release agent is reviewing the changes."]
      }
    ]
  end
end
