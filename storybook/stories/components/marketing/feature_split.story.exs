defmodule JidokaUIStorybook.Marketing.FeatureSplitStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Pairs feature copy with an image or a product example."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.feature_split
        title="Inspect before you approve"
        description="See the revision and its checks."
      >
        <:media>
          <UI.Layout.panel title="Example checks" title_level="h3">
            Three checks passed.
          </UI.Layout.panel>
        </:media>
      </UI.Marketing.feature_split>
    </div>
    """
  end
end
