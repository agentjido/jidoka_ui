defmodule JidokaUIStorybook.Agentic.Agents.PresenceStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Agent.presence/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :idle,
        description:
          "A2. Seven states. Each has a text label and its own mark shape. Set `live` on one presence per agent.",
        attributes: %{state: "idle"}
      },
      %Variation{id: :thinking, attributes: %{state: "thinking"}},
      %Variation{id: :tool, attributes: %{state: "tool", detail: "web.fetch"}},
      %Variation{id: :waiting, attributes: %{state: "waiting", detail: "Which key?"}},
      %Variation{id: :paused, attributes: %{state: "paused"}},
      %Variation{id: :failed, attributes: %{state: "failed"}},
      %Variation{id: :stopped, attributes: %{state: "stopped"}}
    ]
  end
end
