defmodule JidokaUIStorybook.Agentic.Oversight.ApprovalRequestStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.approval_request/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :ready,
        description:
          "H1. One exact action with allow once, allow always, or deny. A stale revision disables Allow.",
        attributes: %{
          id: "approval-7",
          agent: "Release agent",
          action: "publish the release checklist",
          target: "Release checklist rc-12",
          permission: "release.publish",
          effect: "Publishes one checklist to the release desk.",
          revision: 3,
          requested: "2 minutes ago",
          on_decide: "decide"
        },
        slots: [
          "<:evidence><p>Two verified artifacts. Signatures pass with key B.</p></:evidence>"
        ]
      },
      %Variation{
        id: :stale,
        attributes: %{
          id: "approval-8",
          agent: "Release agent",
          action: "publish the release checklist",
          target: "Release checklist rc-12",
          permission: "release.publish",
          effect: "Publishes one checklist to the release desk.",
          revision: 3,
          stale: true,
          on_decide: "decide"
        }
      }
    ]
  end
end
