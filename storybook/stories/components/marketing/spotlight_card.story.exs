defmodule JidokaUIStorybook.Marketing.SpotlightCardStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Draw attention to a selected resource with the current palette."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.spotlight_card
        title="Release guide"
        description="Review the evidence and approve a revision."
      >
        <:actions>
          <UI.Navigation.link href="#guide" variant="secondary">Read the guide</UI.Navigation.link>
        </:actions>
      </UI.Marketing.spotlight_card>
    </div>
    """
  end
end
