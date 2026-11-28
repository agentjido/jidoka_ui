defmodule JidokaUIStorybook.Marketing.SiteFooterStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Site identity, link groups, and legal text."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.site_footer>
        <:brand><strong>Release Desk</strong></:brand>
        <:group label="Product">
          <ul>
            <li><UI.Navigation.link href="#features">Features</UI.Navigation.link></li>
            <li><UI.Navigation.link href="#plans">Plans</UI.Navigation.link></li>
          </ul>
        </:group>
        <:legal>A Jidoka UI example.</:legal>
      </UI.Marketing.site_footer>
    </div>
    """
  end
end
