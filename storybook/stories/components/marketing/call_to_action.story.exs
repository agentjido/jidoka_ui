defmodule JidokaUIStorybook.Marketing.CallToActionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A callout for the next step."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.call_to_action
        title="Review a sample release"
        description="Use a fixture workspace to try an approval."
      >
        <:actions>
          <UI.Navigation.link href="#start" variant="primary">Open the example</UI.Navigation.link>
        </:actions>
      </UI.Marketing.call_to_action>
    </div>
    """
  end
end
