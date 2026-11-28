defmodule JidokaUIStorybook.ShellStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Layout.shell/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :contrast_header,
        attributes: %{header_tone: "contrast"},
        slots: [
          "<:brand><strong>Maintenance desk</strong></:brand>",
          "<:navigation><Jidoka.UI.Navigation.link href=\"/storybook/templates/review_console\" variant=\"nav\" current>Daily review</Jidoka.UI.Navigation.link></:navigation>",
          "<Jidoka.UI.Layout.panel title=\"Review queue\">Two cases need a decision.</Jidoka.UI.Layout.panel>"
        ]
      },
      %Variation{
        id: :workbench,
        slots: [
          "<:brand><strong>Maintenance desk</strong></:brand>",
          "<:navigation><Jidoka.UI.Navigation.link href=\"/storybook/templates/cases_workbench\" variant=\"nav\" current>Cases</Jidoka.UI.Navigation.link></:navigation>",
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Preferences</Jidoka.UI.Button.button></:actions>",
          "<Jidoka.UI.Layout.panel title=\"Review queue\">Two cases need a decision.</Jidoka.UI.Layout.panel>",
          "<:footer>Source records refresh hourly.</:footer>"
        ]
      },
      %Variation{
        id: :minimal,
        slots: [
          "<:brand><strong>Release desk</strong></:brand>",
          "<p>Today’s release checks.</p>"
        ]
      }
    ]
  end
end
