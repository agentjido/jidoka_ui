defmodule JidokaUIStorybook.Marketing.SiteHeaderStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A responsive site header with a native compact menu."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.site_header>
        <:brand><UI.Navigation.link href="#home">Release Desk</UI.Navigation.link></:brand>
        <:item href="#features" label="Features" />
        <:item href="#plans" label="Plans" />
        <:actions>
          <UI.Navigation.link href="#start" variant="secondary">Get started</UI.Navigation.link>
        </:actions>
      </UI.Marketing.site_header>
    </div>
    """
  end
end
