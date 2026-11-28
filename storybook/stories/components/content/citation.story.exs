defmodule JidokaUIStorybook.CitationStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Content.citation/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :source,
        attributes: %{href: "/storybook/templates/evidence_content"},
        slots: ["Dependency scan output"]
      }
    ]
  end
end
