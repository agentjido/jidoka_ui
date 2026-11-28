defmodule JidokaUIStorybook.ApprovalPanelStory do
  use PhoenixStorybook.Story, :component

  alias JidokaUIStorybook.Demo.Approval

  def function, do: &Jidoka.UI.Review.approval_panel/1
  def render_source, do: :function
  def extra_sources, do: ["../../storybook/lib/demo/approval.ex"]

  def variations do
    attributes = %{
      title: "Release approval",
      dialog_title: "Publish checklist?",
      action: %{
        id: "publish-checklist",
        revision: 3,
        target: "Release checklist",
        permission: "release.publish",
        effect: "Publish one checklist to the release desk."
      },
      on_open_change: "dialog",
      on_confirm: "approve"
    }

    evidence = "<:evidence><p>The checklist includes two verified artifacts.</p></:evidence>"

    [
      %Variation{id: :ready, attributes: attributes, slots: [evidence]},
      %Variation{
        id: :stale_revision,
        attributes: Map.put(attributes, :result, Approval.result(:stale)),
        slots: [evidence]
      },
      %Variation{
        id: :action_failed,
        attributes: Map.merge(attributes, %{available: false, result: Approval.result(:failed)}),
        slots: [
          evidence,
          "<:recovery><Jidoka.UI.Button.button variant=\"secondary\" phx-click=\"retry\">Retry</Jidoka.UI.Button.button></:recovery>"
        ]
      }
    ]
  end
end
