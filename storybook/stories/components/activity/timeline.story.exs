defmodule JidokaUIStorybook.TimelineStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Activity.timeline/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :two_events,
        attributes: %{label: "Audit history"},
        slots: [
          "<Jidoka.UI.Activity.audit_event title=\"Started audit\" time=\"09:12\" datetime=\"09:12\" actor=\"Release agent\" />",
          "<Jidoka.UI.Activity.audit_event title=\"Saved inventory\" time=\"08:53\" datetime=\"08:53\" />"
        ]
      },
      %Variation{
        id: :kinds_and_days,
        description: "Badges show who or what acted. Retries are condensed.",
        attributes: %{label: "Audit history"},
        slots: [
          "<Jidoka.UI.Activity.audit_event kind=\"decision\" title=\"Approved publish\" time=\"09:20\" datetime=\"09:20\" actor=\"Mike H.\" />",
          "<Jidoka.UI.Activity.audit_event kind=\"evidence\" title=\"Attached dependency scan output\" time=\"09:14\" datetime=\"09:14\" actor=\"Release agent\" />",
          "<Jidoka.UI.Activity.audit_event kind=\"retry\" condensed title=\"Retried dependency fetch\" time=\"09:13\" datetime=\"09:13\" actor=\"Release agent\" />",
          "<Jidoka.UI.Activity.audit_event kind=\"agent\" title=\"Started audit\" time=\"09:12\" datetime=\"09:12\" actor=\"Release agent\" />",
          "<Jidoka.UI.Activity.timeline_break label=\"Yesterday\" />",
          "<Jidoka.UI.Activity.audit_event kind=\"artifact\" title=\"Saved inventory\" time=\"17:40\" datetime=\"17:40\" />"
        ]
      }
    ]
  end
end
