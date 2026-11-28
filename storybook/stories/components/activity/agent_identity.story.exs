defmodule JidokaUIStorybook.AgentIdentityStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Activity.agent_identity/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :named, attributes: %{name: "Release agent", initials: "RA"}},
      %Variation{
        id: :with_status,
        attributes: %{
          name: "Release agent",
          initials: "RA",
          description: "Checks repository health"
        },
        slots: ["<:status><Jidoka.UI.Feedback.status_indicator state=\"ready\" /></:status>"]
      }
    ]
  end
end
