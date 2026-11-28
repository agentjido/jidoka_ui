defmodule JidokaUIStorybook.Chelekom.AccordionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Accordion, as: Example

  def doc, do: "Expand a section in a set of related panels."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.accordion id="example-accordion">
        <:item title="Source" open>Event stream from the release service.</:item>
        <:item title="Verification">The last check passed at 10:42.</:item>
        <:item title="Restricted notes" disabled>Private record.</:item>
      </Example.accordion>
    </div>
    """
  end
end
