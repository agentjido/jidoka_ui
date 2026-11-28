defmodule JidokaUIStorybook.AlertStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Feedback.alert/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :information,
        attributes: %{title: "Evidence refreshed"},
        slots: ["Source data is ready to review."]
      },
      %Variation{
        id: :warning,
        attributes: %{tone: "warning", title: "Evidence is stale", dismissible: true},
        slots: [
          "The source has changed since the last check.",
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Refresh</Jidoka.UI.Button.button></:actions>"
        ]
      },
      %Variation{
        id: :error,
        attributes: %{tone: "danger", title: "Scan failed", urgency: "polite"},
        slots: ["The package source did not respond."]
      }
    ]
  end
end
