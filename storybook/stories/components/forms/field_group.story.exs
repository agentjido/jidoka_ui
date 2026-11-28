defmodule JidokaUIStorybook.FieldGroupStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Field.group/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :frequency,
        attributes: %{label: "Summary frequency"},
        slots: [
          "<Jidoka.UI.Field.input id=\"summary-daily\" name=\"frequency\" label=\"Daily\" type=\"radio\" value=\"daily\" checked />",
          "<Jidoka.UI.Field.input id=\"summary-weekly\" name=\"frequency\" label=\"Weekly\" type=\"radio\" value=\"weekly\" />"
        ]
      }
    ]
  end
end
