defmodule JidokaUIStorybook.ChatPanelStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.panel/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :side_panel,
        attributes: %{title: "Release discussion", description: "Replies in this thread"},
        slots: ["<:trigger>Open thread</:trigger>", "<p>The release notes are ready.</p>"]
      },
      %Variation{
        id: :dialog,
        attributes: %{title: "Build output", side: "center"},
        slots: ["<:trigger>Open build output</:trigger>", "<p>All checks passed.</p>"]
      }
    ]
  end
end
