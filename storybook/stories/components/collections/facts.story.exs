defmodule JidokaUIStorybook.FactsStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Data.facts/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :evidence,
        slots: [
          "<:item label=\"Repository\">example/tooling</:item>",
          "<:item label=\"Reference\"><code>run-42</code></:item>",
          "<:item label=\"Coverage\">4 repositories</:item>"
        ]
      }
    ]
  end
end
