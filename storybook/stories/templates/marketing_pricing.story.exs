defmodule JidokaUIStorybook.MarketingPricingStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Controls, Field, Marketing, Navigation}
  alias Jidoka.UI.Chelekom.Tabs
  alias JidokaUIStorybook.PageCatalog

  def doc, do: "Compare plans, check common questions, and find the next step."

  @impl Phoenix.LiveView
  def mount(_, session, socket) do
    theme = session["theme"]

    {:ok,
     assign(socket,
       period: "monthly",
       pricing_view: "cards",
       product: PageCatalog.story_link("/storybook", "/templates/marketing", theme),
       contact:
         PageCatalog.story_link("/storybook", "/templates/marketing_about", theme) <>
           "#about-contact",
       review: PageCatalog.story_link("/storybook", "/templates/agent_run_review", theme),
       newsletter:
         PageCatalog.story_link("/storybook", "/templates/marketing_subscription", theme)
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("pricing-view", %{"view" => view}, socket) when view in ~w(cards tabs switch),
    do: {:noreply, assign(socket, :pricing_view, view)}

  def handle_event("billing-period", %{"value" => period}, socket)
      when period in ~w(monthly annual),
      do: {:noreply, assign(socket, :period, period)}

  def handle_event("billing-switch", %{"checked" => checked}, socket),
    do: {:noreply, assign(socket, :period, if(checked, do: "annual", else: "monthly"))}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="marketing-preview">
      <Marketing.site_header skip_to="#pricing-main">
        <:brand><Navigation.link href={@product}>Release Desk</Navigation.link></:brand>
        <:item href="#pricing-plans" label="Plans" />
        <:item href="#pricing-compare" label="Compare" />
        <:item href="#pricing-faq" label="FAQ" />
        <:actions>
          <Navigation.link href={@contact} variant="secondary">Contact us</Navigation.link>
        </:actions>
      </Marketing.site_header>

      <main id="pricing-main" tabindex="-1">
        <Marketing.hero
          title="Release Desk pricing"
          description="Compare workspaces, review records, and support for your team."
        />

        <Marketing.pricing
          id="pricing-plans"
          title="Choose a plan"
          description="These are sample plans and prices."
          layout={if(@pricing_view == "switch", do: "horizontal", else: "grid")}
        >
          <:controls>
            <form phx-change="pricing-view">
              <Field.input
                id="pricing-view"
                name="view"
                label="Pricing layout"
                type="select"
                options={[
                  {"Cards", "cards"},
                  {"Billing period tabs", "tabs"},
                  {"Horizontal with switch", "switch"}
                ]}
                value={@pricing_view}
              />
            </form>
            <Tabs.tabs
              :if={@pricing_view == "tabs"}
              id="pricing-period"
              value={@period}
              on_change="billing-period"
              aria-label="Billing period"
            >
              <:tab value="monthly">Monthly</:tab>
              <:tab value="annual">Annual</:tab>
              <:panel value="monthly">Sample prices per month.</:panel>
              <:panel value="annual">Sample prices per year.</:panel>
            </Tabs.tabs>
            <Controls.switch
              :if={@pricing_view == "switch"}
              id="pricing-annual"
              label="Bill annually"
              checked={@period == "annual"}
              on_change="billing-switch"
            />
          </:controls>
          <:plan name="Developer" price="Free">
            <ul>
              <li>One workspace</li><li>Local review runs</li>
            </ul>
            <Navigation.link href={@review} variant="secondary">Try the review example</Navigation.link>
          </:plan>
          <:plan
            name="Team"
            price={if(@period == "annual", do: "$290", else: "$29")}
            interval={if(@period == "annual", do: "/ year", else: "/ month")}
            highlight
          >
            <ul>
              <li>Ten shared workspaces</li><li>Shared release history</li>
            </ul>
            <Navigation.link href="#pricing-compare" variant="primary">Compare Team features</Navigation.link>
          </:plan>
          <:plan name="Enterprise" price="Contact us">
            <ul>
              <li>Custom workspaces</li><li>Dedicated support</li>
            </ul>
            <Navigation.link href={@contact} variant="secondary">Ask about Enterprise</Navigation.link>
          </:plan>
        </Marketing.pricing>

        <Marketing.section id="pricing-compare" title="Compare plan features" tone="muted">
          <Marketing.comparison
            caption="Plan limits and support"
            columns={["Developer", "Team", "Enterprise"]}
          >
            <:row label="Workspaces" values={["1", "10", "Custom"]} />
            <:row label="Review history" values={["Local", "Shared", "Shared"]} />
            <:row label="Approval scope" values={["One reviewer", "Team policy", "Custom policy"]} />
            <:row label="Support" values={["Community", "Email", "Dedicated"]} />
          </Marketing.comparison>
        </Marketing.section>

        <Marketing.faq id="pricing-faq" title="Questions about plans">
          <:question title="Can I start with one workspace?">
            Developer includes one workspace for a local review.
          </:question>
          <:question title="Who can approve a release?">
            Your app controls who can approve each action.
          </:question>
          <:question title="Which plan includes dedicated support?">
            Enterprise includes dedicated support and custom workspaces.
          </:question>
        </Marketing.faq>

        <Marketing.call_to_action title="Find the plan for your workflow">
          <:actions>
            <Navigation.link href={@contact} variant="primary">Tell us about your workflow</Navigation.link>
            <Navigation.link href={@newsletter} variant="secondary">Subscribe to release notes</Navigation.link>
          </:actions>
        </Marketing.call_to_action>
      </main>

      <Marketing.site_footer>
        <:brand>
          <strong>Release Desk</strong><p>Release review for Jido workflows.</p>
        </:brand>
        <:group label="Product">
          <ul>
            <li><Navigation.link href={@product}>Product overview</Navigation.link></li>
            <li><Navigation.link href={@contact}>About &amp; Contact</Navigation.link></li>
          </ul>
        </:group>
        <:legal>Release Desk is an example built with Jidoka UI.</:legal>
      </Marketing.site_footer>
    </div>
    """
  end
end
