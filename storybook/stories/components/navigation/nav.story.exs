defmodule JidokaUIStorybook.NavStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Navigation.nav/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :section_links,
        attributes: %{label: "Workspace navigation"},
        slots: [
          "<:item><Jidoka.UI.Navigation.link href=\"/storybook/templates/cases_workbench\" variant=\"nav\" current>Cases</Jidoka.UI.Navigation.link></:item>",
          "<:item><Jidoka.UI.Navigation.link href=\"/storybook/templates/activity\" variant=\"nav\">Activity</Jidoka.UI.Navigation.link></:item>"
        ]
      },
      %Variation{
        id: :breadcrumbs,
        attributes: %{label: "Location", variant: "breadcrumbs"},
        slots: [
          "<:item><Jidoka.UI.Navigation.link href=\"/storybook/templates/cases_workbench\">Cases</Jidoka.UI.Navigation.link></:item>",
          "<:item>Package review</:item>"
        ]
      },
      %Variation{
        id: :route_tabs,
        attributes: %{label: "Case views", variant: "tabs"},
        slots: [
          "<:item><Jidoka.UI.Navigation.link href=\"/storybook/templates/cases_workbench\" variant=\"nav\" current>Work</Jidoka.UI.Navigation.link></:item>",
          "<:item><Jidoka.UI.Navigation.link href=\"/storybook/templates/evidence_content\" variant=\"nav\">Evidence</Jidoka.UI.Navigation.link></:item>"
        ]
      }
    ]
  end
end
