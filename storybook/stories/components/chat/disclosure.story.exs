defmodule JidokaUIStorybook.ChatDisclosureStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Chat.disclosure/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :collapsed,
        attributes: %{title: "Agent activity", kind: "activity", summary: "2 steps"},
        slots: ["<p>Read the release notes.</p><p>Checked the build result.</p>"]
      },
      %Variation{
        id: :expanded,
        attributes: %{title: "Sources", kind: "sources", open: true},
        slots: ["<p>Build report from the main branch.</p>"]
      }
    ]
  end
end
