defmodule JidokaUIStorybook.MetricStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.metric/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :count,
        attributes: %{label: "Repositories", value: 12, description: "4 need review"}
      },
      %Variation{
        id: :linked,
        attributes: %{label: "Cases due", value: 4, href: "/storybook/templates/cases_workbench"}
      },
      %Variation{
        id: :live_navigation,
        attributes: %{
          label: "Decisions due",
          value: 2,
          description: "Cases to review",
          navigate: "/storybook/templates/review_console"
        }
      },
      %Variation{
        id: :compact,
        attributes: %{
          label: "Changed in 24 hours",
          value: 267,
          description: "New, changed, or verified",
          href: "/storybook/templates/review_console",
          variant: "compact"
        }
      }
    ]
  end
end
