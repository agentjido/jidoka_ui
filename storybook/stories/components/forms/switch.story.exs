defmodule JidokaUIStorybook.SwitchStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Controls.switch/1
  def render_source, do: :function

  def variations do
    [
      %Variation{id: :off, attributes: %{label: "Run scans on schedule", name: "enabled"}},
      %Variation{
        id: :on,
        attributes: %{label: "Run scans on schedule", name: "enabled", checked: true}
      },
      %Variation{
        id: :read_only,
        attributes: %{label: "Run scans on schedule", checked: true, readonly: true}
      },
      %Variation{id: :disabled, attributes: %{label: "Run scans on schedule", disabled: true}}
    ]
  end
end
