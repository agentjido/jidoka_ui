defmodule JidokaUIStorybook.SplitStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Layout.split/1
  def render_source, do: :function
  def layout, do: :one_column

  def variations do
    [
      %Variation{
        id: :evidence_rail,
        attributes: %{rail_label: "Supporting evidence"},
        slots: [
          "<Jidoka.UI.Layout.panel title=\"Case details\">Review the package update.</Jidoka.UI.Layout.panel>",
          "<:rail><Jidoka.UI.Layout.panel surface=\"well\" title=\"Evidence\">Source checks passed.</Jidoka.UI.Layout.panel></:rail>"
        ]
      }
    ]
  end
end
