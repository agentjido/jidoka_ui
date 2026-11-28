defmodule JidokaUIStorybook.Marketing.ArticleHeaderStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Show the article title, summary, and date."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.article_header
        title="Review the exact revision"
        description="Use the source revision to tell when an approval must be requested again."
        author="Release Desk team"
        published_on={~D[2026-11-26]}
        date_label="November 26, 2026"
      >
        <:navigation>
          <UI.Navigation.link href="#journal">Release journal</UI.Navigation.link>
        </:navigation>
      </UI.Marketing.article_header>
    </div>
    """
  end
end
