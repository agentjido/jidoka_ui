defmodule JidokaUIStorybook.SegmentedControlStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Controls.segmented_control/1
  def render_source, do: :function

  def variations do
    [
      %Variation{
        id: :frequency,
        attributes: %{
          label: "Run frequency",
          name: "frequency",
          value: "daily",
          options: [{"Daily", "daily"}, {"Weekly", "weekly"}]
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{
          label: "Run frequency",
          name: "locked_frequency",
          value: "weekly",
          options: [{"Daily", "daily"}, {"Weekly", "weekly"}],
          disabled: true
        }
      }
    ]
  end
end
