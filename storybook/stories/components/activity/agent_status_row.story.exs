defmodule JidokaUIStorybook.Activity.AgentStatusRowStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Activity.agent_status_row/1
  def render_source, do: :function

  def template,
    do: ~s(<Jidoka.UI.Data.record_list><.psb-variation /></Jidoka.UI.Data.record_list>)

  def variations do
    [
      %Variation{
        id: :available,
        attributes: %{
          name: "Ledger",
          initials: "LG",
          description: "Release reviewer",
          state: "ready",
          status: "Available"
        }
      },
      %Variation{
        id: :blocked,
        attributes: %{
          name: "Intake",
          initials: "IN",
          description: "Source importer",
          state: "failed",
          status: "Blocked"
        }
      },
      %Variation{
        id: :unknown,
        attributes: %{name: "Relay", initials: "RL", state: "unknown", status: "Unknown"}
      }
    ]
  end
end
