defmodule JidokaUIStorybook.EvidencePanelStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Review.evidence_panel/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :with_source,
        attributes: %{title: "Evidence coverage"},
        slots: [
          "<Jidoka.UI.Feedback.status_indicator state=\"current\" />",
          "<p>Four repositories have a source snapshot.</p>",
          "<:source href=\"/storybook/templates/evidence_content\">Dependency scan output</:source>"
        ]
      },
      %Variation{
        id: :missing,
        attributes: %{title: "Evidence coverage"},
        slots: [
          "<Jidoka.UI.Feedback.status_indicator state=\"unknown\" />",
          "<p>Open a case to see its source.</p>"
        ]
      }
    ]
  end
end
