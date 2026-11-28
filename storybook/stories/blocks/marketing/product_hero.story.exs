defmodule JidokaUIStorybook.ProductHeroBlockStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc do
    "Copy the hero and media frame into a public page. Supply the heading, action URL, and preview content."
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <UI.Marketing.hero
      title="Review releases in one place"
      description="See the checks, evidence, and decisions for each release."
    >
      <:actions>
        <UI.Navigation.link href="/storybook/templates/marketing" variant="primary">
          View product page
        </UI.Navigation.link>
      </:actions>
      <:media>
        <UI.Marketing.media_frame caption="One release check">
          <UI.Layout.panel title="Publish Phoenix SDK" title_level="h3">
            <UI.Feedback.status_indicator state="warning" label="Needs review" />
            <p>Release notes are ready. One dependency check is pending.</p>
          </UI.Layout.panel>
        </UI.Marketing.media_frame>
      </:media>
    </UI.Marketing.hero>
    """
  end
end
