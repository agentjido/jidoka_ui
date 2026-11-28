defmodule JidokaUIStorybook.Actions.ButtonGroupStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Group related actions without combining their keyboard stops."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Button.group label="Review actions">
        <UI.Button.button>Approve</UI.Button.button>
        <UI.Button.button variant="secondary">Request changes</UI.Button.button>
        <UI.Button.button variant="quiet">Cancel</UI.Button.button>
      </UI.Button.group>
    </div>
    """
  end
end
