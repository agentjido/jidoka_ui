defmodule JidokaUIStorybook.MarketingAboutStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Field, Marketing, Navigation}
  alias JidokaUIStorybook.{Demo.Contact, PageCatalog}

  def doc, do: "Explain the product, show what it does, and accept a sample contact request."
  def extra_sources, do: ["../../lib/demo/contact.ex"]

  @questions [
    {"How do I start a review?", "Open a release run and check its revision and test results."},
    {"Where are my decisions?", "Open the run history to find the decision and its evidence."},
    {"Where can I report a problem?", "Send us the run ID and the step that needs help."}
  ]

  @impl Phoenix.LiveView
  def mount(_, session, socket) do
    theme = session["theme"]

    {:ok,
     assign(socket,
       faq_view: "accordion",
       query: "",
       matches: @questions,
       product: PageCatalog.story_link("/storybook", "/templates/marketing", theme),
       pricing: PageCatalog.story_link("/storybook", "/templates/marketing_pricing", theme),
       journal: PageCatalog.story_link("/storybook", "/templates/release_journal", theme),
       newsletter:
         PageCatalog.story_link("/storybook", "/templates/marketing_subscription", theme)
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("faq-view", %{"view" => view}, socket)
      when view in ~w(disclosure accordion columns search),
      do: {:noreply, assign(socket, :faq_view, view)}

  def handle_event("find-help", %{"q" => query}, socket) do
    term = query |> String.trim() |> String.downcase()

    matches =
      Enum.filter(@questions, fn {title, answer} ->
        String.contains?(String.downcase(title <> " " <> answer), term)
      end)

    {:noreply, assign(socket, query: query, matches: matches)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, :questions, @questions)

    ~H"""
    <div class="marketing-preview">
      <Marketing.site_header skip_to="#about-main">
        <:brand><Navigation.link href={@product}>Release Desk</Navigation.link></:brand>
        <:item href="#about-story" label="Our approach" />
        <:item href={@pricing} label="Pricing" />
        <:actions>
          <Navigation.link href="#about-contact" variant="secondary">Contact us</Navigation.link>
        </:actions>
      </Marketing.site_header>

      <main id="about-main" tabindex="-1">
        <Marketing.hero
          title="About Release Desk"
          description="Give release reviewers one place to read the evidence, approve changes, and find the decision later."
        />

        <Marketing.section id="about-story" title="Our approach to release review" width="narrow">
          <Marketing.prose>
            <p>
              A release can have test results in one system and approval notes in another. Release Desk
              puts the run, its evidence, and the proposed change in the same view.
            </p>
            <p>
              Each decision records the revision that the reviewer saw. The team can inspect that record
              if it needs to explain or repeat the release later.
            </p>
          </Marketing.prose>
        </Marketing.section>

        <Marketing.stats title="What a review includes">
          <:metric label="revision per decision" value="1" />
          <:metric label="evidence types in the sample" value="3" />
          <:metric label="approval steps in the sample" value="2" />
        </Marketing.stats>

        <div id="about-contact" tabindex="-1">
          <.live_component module={Contact} id="marketing-about-contact" />
        </div>

        <Marketing.section id="about-help" title="Help center" tone="muted">
          <Marketing.feature_grid title="Support and company information">
            <:item title="Find an answer">
              <Navigation.link href="#about-faq">Search common questions</Navigation.link>
            </:item>
            <:item title="Read product updates">
              <Navigation.link href={@journal}>Release Journal</Navigation.link><br />
              <Navigation.link href={@newsletter}>Subscribe to release notes</Navigation.link>
            </:item>
            <:item title="Company details">
              <address>
                Release Desk · Sample office<br />100 Workshop Lane<br />Madison, WI 53703
              </address>
            </:item>
          </Marketing.feature_grid>
        </Marketing.section>

        <Marketing.section id="about-faq" title="Common questions">
          <form phx-change="faq-view" class="jidoka-marketing-actions">
            <Field.input
              id="about-faq-view"
              name="view"
              label="Answer layout"
              type="select"
              value={@faq_view}
              options={[
                {"Accordion", "accordion"},
                {"Disclosures", "disclosure"},
                {"Columns", "columns"},
                {"Search", "search"}
              ]}
            />
          </form>
          <form :if={@faq_view == "search"} phx-submit="find-help" class="jidoka-marketing-actions">
            <Field.input
              id="about-find-help"
              name="q"
              label="Search questions"
              type="search"
              value={@query}
            />
            <Button.button type="submit">Find answers</Button.button>
          </form>
          <p :if={@faq_view == "search"} role="status">
            {length(@matches)} {if(length(@matches) == 1, do: "answer", else: "answers")} found.
          </p>
          <ul :if={@faq_view == "search"} class="jidoka-stack">
            <li :for={{title, answer} <- @matches}>
              <strong>{title}</strong><p>{answer}</p>
            </li>
            <li :if={@matches == []}>
              <Navigation.link href="#about-contact">Ask us a question</Navigation.link>
            </li>
          </ul>
          <Marketing.faq
            :if={@faq_view != "search"}
            title="Release Desk help"
            variant={@faq_view}
            accordion_id="about-answers"
          >
            <:question :for={{title, answer} <- @questions} title={title}>{answer}</:question>
          </Marketing.faq>
        </Marketing.section>
      </main>

      <Marketing.site_footer>
        <:brand>
          <strong>Release Desk</strong><p>Release review for Jido workflows.</p>
        </:brand>
        <:group label="Product">
          <ul>
            <li><Navigation.link href={@product}>Product overview</Navigation.link></li>
            <li><Navigation.link href={@pricing}>Pricing</Navigation.link></li>
            <li><Navigation.link href={@journal}>Release Journal</Navigation.link></li>
          </ul>
        </:group>
        <:legal>Release Desk is an example built with Jidoka UI.</:legal>
      </Marketing.site_footer>
    </div>
    """
  end
end
