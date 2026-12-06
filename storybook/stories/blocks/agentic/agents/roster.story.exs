defmodule JidokaUIStorybook.Agentic.Agents.RosterStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Agent.roster/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :default,
        description:
          "A5. Who works on the task and who owns it now. The handoff brief moves ownership. `on_accept` receives `item_id`.",
        attributes: %{
          id: "task-roster",
          on_accept: "accept_handoff",
          participants: [
            %{id: "a1", name: "Researcher", kind: "agent", state: "idle"},
            %{id: "a2", name: "Writer", kind: "agent", state: "thinking", owner: true},
            %{id: "p1", name: "Mike", kind: "person"}
          ],
          handoff: %{
            from: "Researcher",
            to: "Writer",
            reason: "Research is complete.",
            summary: "Five sources support the release note. Two need a date check.",
            open_items: ["Check the date in source 3", "Confirm the version number"]
          }
        }
      }
    ]
  end
end
