defmodule JidokaUIStorybook.Components.FormValidationStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Controls, Field}

  def doc,
    do:
      "C3. The summary links to each field and takes focus after a failed submit. Errors show an icon and text. Mark optional fields, not required ones."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <form
      class="jidoka-ui"
      style="display: grid; gap: 1rem; padding: 1rem; max-width: 32rem;"
      phx-submit="save"
    >
      <Controls.validation_summary id="agent-errors" focus>
        <:error field_id="agent-name">Enter an agent name.</:error>
        <:error field_id="agent-budget">Enter a budget of 1 or more.</:error>
      </Controls.validation_summary>
      <Field.input
        id="agent-name"
        name="name"
        label="Agent name"
        value=""
        errors={["Enter an agent name."]}
      />
      <Field.input
        id="agent-budget"
        name="budget"
        type="number"
        label="Daily budget (USD)"
        value="0"
        errors={["Enter a budget of 1 or more."]}
      />
      <Field.input id="agent-notes" name="notes" label="Notes" optional value="" />
    </form>
    """
  end
end
