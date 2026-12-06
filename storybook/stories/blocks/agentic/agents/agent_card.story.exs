defmodule JidokaUIStorybook.Agentic.Agents.AgentCardStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Agent.card/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "A1. Name, role, model, tools, state, owner, and last run. The name links to the agent.",
        attributes: %{
          id: "agent-release",
          name: "Release agent",
          role: "Publishes signed release candidates",
          model: "claude-sonnet-5-5",
          owner: "Platform team",
          last_run: "Run 42, 3 minutes ago",
          state: "tool",
          state_detail: "web.fetch",
          tools: ["web.fetch", "release.publish", "fs.read"],
          navigate: "#"
        }
      }
    ]
  end
end
