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
        id: :agent_generated,
        description:
          "Agent-written content keeps its label and review state until a person reviews it.",
        attributes: %{
          author: "Release agent",
          initials: "RA",
          description: "Repository checks",
          time: "09:12",
          generated: true
        },
        slots: [
          "The checks passed. Three licences changed since 2.4, all permissive. See the <Jidoka.UI.Content.citation href=\"#\" index={1}>dependency scan output</Jidoka.UI.Content.citation>.",
          "<:details><Jidoka.UI.Content.provenance><:fact label=\"Inference\">Default profile</:fact><:fact label=\"Tools\"><code>dependency_scan</code>, <code>license_diff</code></:fact><:fact label=\"Sources\">1 scan output, 1 lockfile</:fact><:fact label=\"Run\">09:11, 42 s</:fact><:actions><Jidoka.UI.Button.button variant=\"quiet\" phx-click=\"review\">Mark reviewed</Jidoka.UI.Button.button></:actions></Jidoka.UI.Content.provenance></:details>"
        ]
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
