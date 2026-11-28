defmodule JidokaUIStorybook.DisclosureStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Navigation.disclosure/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :collapsed,
        slots: ["<:summary>Show source details</:summary>", "<p>The scan completed at 09:14.</p>"]
      },
      %Variation{
        id: :open,
        attributes: %{open: true},
        slots: ["<:summary>Source details</:summary>", "<p>The scan completed at 09:14.</p>"]
      },
      %Variation{
        id: :section,
        attributes: %{variant: "section"},
        slots: [
          "<:summary>Evidence coverage <span>· 1 source needs a refresh</span></:summary>",
          "<p>Last complete scan yesterday. Refresh the source before relying on the result.</p>"
        ]
      },
      %Variation{
        id: :open_section,
        attributes: %{variant: "section", open: true},
        slots: [
          "<:summary>Filter results</:summary>",
          "<Jidoka.UI.Field.input type=\"search\" id=\"disclosure-filter-results\" name=\"query\" label=\"Search evidence\" />"
        ]
      },
      %Variation{
        id: :popup,
        attributes: %{
          popup: true,
          summary_attrs: %{
            "aria-label" => "Open evidence sources",
            id: "evidence-preview-trigger"
          },
          body_class: "jidoka-stack"
        },
        slots: [
          "<:summary>Evidence current</:summary>",
          "<Jidoka.UI.Navigation.link href=\"/storybook/templates/evidence_content\">Open sources</Jidoka.UI.Navigation.link>"
        ]
      }
    ]
  end
end
