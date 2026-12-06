defmodule JidokaUIStorybook.Agentic.Oversight.ApprovalInboxStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Oversight.approval_inbox/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :inbox,
        description: "H2. Queued decisions across agents with batch actions and stale detection.",
        attributes: %{
          id: "inbox",
          selected: ["r1"],
          on_select: "select_requests",
          on_batch: "batch_decide",
          on_open: "open_request",
          requests: [
            %{
              id: "r1",
              agent: "Release agent",
              action: "publish rc-12",
              target: "release.publish",
              age: "2 min"
            },
            %{
              id: "r2",
              agent: "Notes writer",
              action: "send the summary email",
              target: "mail.send",
              age: "9 min"
            },
            %{
              id: "r3",
              agent: "Triage agent",
              action: "close 4 issues",
              target: "issues.close",
              age: "1 h",
              stale: true
            }
          ]
        }
      }
    ]
  end
end
