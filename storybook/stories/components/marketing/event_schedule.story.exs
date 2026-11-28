defmodule JidokaUIStorybook.Marketing.EventScheduleStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Marketing.event_schedule/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :workshop,
        attributes: %{id: "sample-workshop", title: "Release review workshop"},
        slots: [
          ~s(<:session title="Review one exact change" starts_at={~U[2026-12-04 15:00:00Z]} track="Review" speaker="Devon Soto" />),
          ~s(<:session title="Trace check output to a source" starts_at={~U[2026-12-04 16:00:00Z]} track="Operations" speaker="Sam Lee" />)
        ]
      }
    ]
  end
end
