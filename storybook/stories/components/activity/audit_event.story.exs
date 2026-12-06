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
      },
      %Variation{
        id: :decision,
        attributes: %{
          title: "Approved publish",
          time: "09:20",
          datetime: "09:20",
          actor: "Mike H.",
          kind: "decision"
        }
      },
      %Variation{
        id: :condensed_retry,
        attributes: %{
          title: "Retried dependency fetch",
          time: "09:13",
          datetime: "09:13",
          actor: "Release agent",
          kind: "retry",
          condensed: true
        }
      }
    ]
  end
end
