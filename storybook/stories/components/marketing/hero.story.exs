defmodule JidokaUIStorybook.Marketing.HeroStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A landing-page introduction with actions and optional media."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.hero
        title="Make releases easier to review."
        description="Collect evidence and make a decision on a specific revision."
      >
        <:actions>
          <UI.Navigation.link href="#plans" variant="primary">See plans</UI.Navigation.link>
        </:actions>
      </UI.Marketing.hero>
    </div>
    """
  end
end
