defmodule JidokaUIStorybook.Marketing.ArticleNavigationStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Connect an article to the previous and next entries in a series."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.article_navigation id="related-release-guides">
        <:previous title="Prepare the evidence" href="#prepare" />
        <:next title="Record the decision" href="#record" />
      </UI.Marketing.article_navigation>
    </div>
    """
  end
end
