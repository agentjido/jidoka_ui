defmodule JidokaUIStorybook.LinkStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Navigation.link/1
  def render_source, do: :function

  def variations do
    [
      preview(:inline, "View activity", ~s(href="/storybook/templates/activity")),
      preview(
        :current,
        "Cases",
        ~s(href="/storybook/templates/cases_workbench" variant="nav" current)
      ),
      preview(
        :button_style,
        "View evidence",
        ~s(href="/storybook/templates/evidence_content" variant="secondary")
      )
    ]
  end

  # Storybook also imports Phoenix.Component.link/1. Qualify the tag in each preview.
  defp preview(id, label, attrs) do
    %Variation{
      id: id,
      slots: [label],
      template: """
      <Jidoka.UI.Navigation.link #{attrs}>
        #{label}
      </Jidoka.UI.Navigation.link>
      """
    }
  end
end
