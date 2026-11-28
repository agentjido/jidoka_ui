defmodule JidokaUIStorybook.ValidationSummaryStory do
  use PhoenixStorybook.Story, :component

  def function, do: &Jidoka.UI.Controls.validation_summary/1
  def render_source, do: :function

  def template do
    """
    <div class="jidoka-stack"><.psb-variation /><Jidoka.UI.Field.input id="validation-schedule" name="schedule" label="Schedule name" errors={["Enter a schedule name."]} /></div>
    """
  end

  def variations do
    [
      %Variation{
        id: :linked_error,
        attributes: %{title: "Check the form"},
        slots: [
          "<:error field_id=\"validation-schedule\">Enter a schedule name.</:error>",
          "<:error>Review the selected repositories.</:error>"
        ]
      }
    ]
  end
end
