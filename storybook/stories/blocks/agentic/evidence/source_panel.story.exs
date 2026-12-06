defmodule JidokaUIStorybook.Agentic.Evidence.SourcePanelStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Evidence.source_panel/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :sources,
        description: "E1. Numbered sources with excerpts. Citation markers link to them.",
        attributes: %{
          id: "answer-sources",
          selected: 2,
          sources: [
            %{
              index: 1,
              title: "Release checklist rc-12",
              href: "#",
              origin: "Docs",
              excerpt: "Every release needs two verified artifacts.",
              freshness: "verified"
            },
            %{
              index: 2,
              title: "Key rotation note",
              href: "#",
              origin: "Thread, 3 Dec",
              excerpt: "Key A retires on 1 December.",
              freshness: "stale"
            }
          ]
        }
      }
    ]
  end
end
