defmodule JidokaUIStorybook.Directory.ToolCardStory do
  use PhoenixStorybook.Story, :component

  alias Jidoka.UI.Directory
  alias PhoenixStorybook.Stories.Variation

  def function, do: &Directory.tool_card/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :available,
        attributes: %{
          name: "Revision inspector",
          category: "Review",
          description: "Check the source and revision before a release decision.",
          capabilities: ["Read evidence", "Compare revisions"],
          availability: "Available"
        },
        slots: [
          "<:actions><Jidoka.UI.Navigation.link href=\"/storybook/templates/tool_directory\">Open directory</Jidoka.UI.Navigation.link></:actions>"
        ]
      },
      %Variation{
        id: :approval_required,
        attributes: %{
          name: "Cross-workspace evidence and approval history comparison",
          category: "Review",
          description: "Compare the evidence for two reviews before requesting access.",
          capabilities: ["Read review history", "Compare approvals"],
          state: "warning",
          availability: "Access required"
        }
      }
    ]
  end
end
