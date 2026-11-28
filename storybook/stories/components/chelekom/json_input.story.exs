defmodule JidokaUIStorybook.Chelekom.JsonInputStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.JsonInput

  def doc, do: "Use a labeled JSON textarea with host validation in Structured settings."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview jidoka-field">
      <label for="example-json">Review rules</label>
      <JsonInput.json_input
        id="example-json"
        value={~s({"scope":"release"})}
        rows={3}
        class="jidoka-input"
      />
    </div>
    """
  end
end
