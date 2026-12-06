defmodule JidokaUIStorybook.Components.InputAdornmentsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Field

  def doc,
    do:
      "C4. Leading and trailing visuals, a character counter that is part of the description, and a loading state for async checks."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 1rem; padding: 1rem; max-width: 32rem;">
      <Field.input id="find-run" name="q" label="Find a run" value="">
        <:leading><Jidoka.UI.Icon.icon name="search" /></:leading>
      </Field.input>
      <Field.input id="agent-slug" name="slug" label="Agent slug" value="release-bot" loading />
      <Field.input
        id="agent-summary"
        name="summary"
        type="textarea"
        label="Summary"
        value="Publishes signed release candidates after the checks pass."
        counter
        maxlength="80"
      />
    </div>
    """
  end
end
