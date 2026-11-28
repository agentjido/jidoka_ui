defmodule JidokaUIStorybook.Content.KbdStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Show a keyboard key without simulating a button."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <p>
        Press
        <UI.Content.kbd>Ctrl</UI.Content.kbd>
        +
        <UI.Content.kbd>K</UI.Content.kbd>
        to open commands.
      </p>
    </div>
    """
  end
end
