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
      }
    ]
  end
end
