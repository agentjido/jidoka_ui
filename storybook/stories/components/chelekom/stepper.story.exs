defmodule JidokaUIStorybook.Chelekom.StepperStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Stepper, as: Example

  def doc, do: "Show the current step in a review."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.stepper id="example-stepper" label="Release review" active={1}>
        <:step label="Collect evidence" description="Complete" />
        <:step label="Review" description="Waiting for approval" />
        <:step label="Apply" description="Pending" />
      </Example.stepper>
    </div>
    """
  end
end
