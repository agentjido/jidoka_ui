defmodule JidokaUIStorybook.Marketing.ArticleGridStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Make guides or release notes easy to browse."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.article_grid title="From the release journal">
        <:article
          title="Review a release"
          href="#guide"
          description="How to check the target and revision."
        />
        <:article
          title="Changes in 0.4"
          href="#changes"
          published_on={~D[2026-11-24]}
          description="A new review queue."
        />
      </UI.Marketing.article_grid>
    </div>
    """
  end
end
