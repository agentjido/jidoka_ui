defmodule JidokaUIStorybook.PageHeaderStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Layout.page_header/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :title, attributes: %{title: "Cases"}},
      %Variation{
        id: :with_description_and_action,
        attributes: %{title: "Cases", description: "Review evidence and decide what to do next."},
        slots: [
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Refresh</Jidoka.UI.Button.button></:actions>"
        ]
      },
      %Variation{
        id: :detail,
        attributes: %{title: "Repository evidence", description: "Checks for the current source."},
        slots: [
          "<:back><Jidoka.UI.Navigation.link navigate=\"/storybook/templates/cases_workbench\">Back to cases</Jidoka.UI.Navigation.link></:back>",
          "<:meta><Jidoka.UI.Badge.badge tone=\"success\">Current</Jidoka.UI.Badge.badge><span>Last checked 09:14</span></:meta>",
          "<:actions><Jidoka.UI.Button.button variant=\"secondary\">Refresh evidence</Jidoka.UI.Button.button></:actions>"
        ]
      }
    ]
  end
end
