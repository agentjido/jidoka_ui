defmodule JidokaUIStorybook.Forms.InputGroupStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Add a prefix and an action next to a labeled input."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Field.input_group>
        <:prefix>https://</:prefix>
        <UI.Field.input id="instance" name="instance" label="Host" value="release.example" />
        <:suffix><UI.Button.button variant="secondary">Check</UI.Button.button></:suffix>
      </UI.Field.input_group>
    </div>
    """
  end
end
