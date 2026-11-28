defmodule JidokaUIStorybook.Chelekom.PillsInputStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.{Pill, PillsInput}

  def doc,
    do: "Place selected labels next to a text field. Use Structured settings for host events."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview jidoka-field">
      <label for="example-pills-input-input">Review labels</label>
      <PillsInput.pills_input id="example-pills-input" placeholder="Type a label">
        <:pills>
          <Pill.pill>smoke</Pill.pill>
        </:pills>
      </PillsInput.pills_input>
    </div>
    """
  end
end
