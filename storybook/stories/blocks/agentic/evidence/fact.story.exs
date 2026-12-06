defmodule JidokaUIStorybook.Agentic.Evidence.FactStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Evidence.fact/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :stale_low,
        description: "E2. A fact with freshness, confidence, and its source.",
        attributes: %{
          label: "Signing key",
          freshness: "stale",
          confidence: "low",
          as_of: "3 Dec",
          source_href: "#answer-sources-2",
          source_index: 2
        },
        slots: ["Key A"]
      },
      %Variation{
        id: :verified,
        attributes: %{
          label: "Artifacts",
          freshness: "verified",
          confidence: "high",
          as_of: "today"
        },
        slots: ["2 of 2 signed"]
      }
    ]
  end
end
