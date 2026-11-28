defmodule JidokaUIStorybook.ClosingSectionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Marketing, Navigation}
  alias JidokaUIStorybook.PageCatalog

  def doc, do: "Close a public page with one next step and the shared footer."

  @impl Phoenix.LiveView
  def mount(_, session, socket), do: {:ok, assign(socket, theme: session["theme"])}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <Marketing.call_to_action
      title="See a release review in action"
      description="Check the evidence and review one release revision."
    >
      <:actions>
        <Navigation.link
          patch={PageCatalog.story_link("/storybook", "/templates/agent_run_review", @theme)}
          variant="primary"
        >
          Open the release review
        </Navigation.link>
      </:actions>
    </Marketing.call_to_action>
    <Marketing.site_footer>
      <:brand>
        <strong>Release Desk</strong><p>Release review for Jido workflows.</p>
      </:brand>
      <:group label="Product">
        <ul>
          <li>
            <Navigation.link patch={
              PageCatalog.story_link("/storybook", "/templates/marketing", @theme)
            }>Product overview</Navigation.link>
          </li>
          <li>
            <Navigation.link patch={
              PageCatalog.story_link("/storybook", "/templates/marketing_pricing", @theme)
            }>Pricing</Navigation.link>
          </li>
        </ul>
      </:group>
    </Marketing.site_footer>
    """
  end
end
