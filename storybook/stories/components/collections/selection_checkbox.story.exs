defmodule JidokaUIStorybook.SelectionCheckboxStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Table.selection_checkbox/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :unselected, attributes: %{label: "Select case"}},
      %Variation{id: :selected, attributes: %{label: "Select case", checked: true}},
      %Variation{id: :mixed, attributes: %{label: "Select visible cases", mixed: true}},
      %Variation{id: :disabled, attributes: %{label: "Select case", disabled: true}}
    ]
  end
end
