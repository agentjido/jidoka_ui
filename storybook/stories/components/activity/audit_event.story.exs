defmodule JidokaUIStorybook.AuditEventStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Activity.audit_event/1
  def render_source, do: :function

  def template do
    """
    <ol class="jidoka-timeline" aria-label="Audit history"><.psb-variation /></ol>
    """
  end

  def variations do
    [
      %Variation{
        id: :with_status,
        attributes: %{
          title: "Saved package inventory",
          time: "08:53",
          datetime: "08:53",
          actor: "Release agent"
        },
        slots: [
          "<:status><Jidoka.UI.Feedback.status_indicator state=\"complete\" /></:status>",
          "The inventory contains four repositories."
        ]
      }
    ]
  end
end
