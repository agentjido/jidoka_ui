defmodule JidokaUIStorybook.MarketingStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias JidokaUIStorybook.PageCatalog

  def doc, do: "A release-tool landing page made from Jidoka UI marketing components."

  @impl Phoenix.LiveView
  def mount(_params, session, socket) do
    theme = session["theme"]

    {:ok,
     assign(socket,
       theme: theme,
       pricing: PageCatalog.story_link("/storybook", "/templates/marketing_pricing", theme),
       about: PageCatalog.story_link("/storybook", "/templates/marketing_about", theme)
     )}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="marketing-preview">
      <UI.Marketing.site_header skip_to="#landing-main">
        <:brand><UI.Navigation.link href="#landing-main">Release Desk</UI.Navigation.link></:brand>
        <:item href="#landing-features" label="Features" />
        <:item href="#landing-plans" label="Plans" />
        <:item href="#landing-faq" label="FAQ" />
        <:actions>
          <UI.Navigation.link href="#landing-plans" variant="secondary">Get started</UI.Navigation.link>
        </:actions>
      </UI.Marketing.site_header>

      <main id="landing-main" tabindex="-1">
        <UI.Marketing.hero
          title="Make every release reviewable."
          description="Give agents a path to prepare a release. Give your team one place to review the evidence, approve changes, and follow the result."
        >
          <:actions>
            <UI.Navigation.link href="#landing-plans" variant="primary">Choose a plan</UI.Navigation.link>
            <UI.Navigation.link href="#landing-features" variant="secondary">See how it works</UI.Navigation.link>
          </:actions>
          <:media>
            <UI.Marketing.media_frame caption="Example review for one release revision.">
              <.release_preview />
            </UI.Marketing.media_frame>
          </:media>
        </UI.Marketing.hero>

        <UI.Marketing.logo_cloud title="Built with the Phoenix and Jido ecosystems">
          <:logo name="Elixir" />
          <:logo name="Phoenix LiveView" />
          <:logo name="Jido" />
          <:logo name="GitHub Actions" />
        </UI.Marketing.logo_cloud>

        <UI.Marketing.feature_grid id="landing-features" title="One place for release decisions">
          <:item
            title="Start from evidence"
            icon="↳"
            description="Attach check results, release notes, and the source revision to the review."
          />
          <:item
            title="Set approval boundaries"
            icon="✓"
            description="Ask for approval on a specific action and state what it can change."
          />
          <:item
            title="Keep a record"
            icon="≡"
            description="See what ran, who approved it, and what the agent reported."
          />
        </UI.Marketing.feature_grid>

        <UI.Marketing.stats title="A release review at a glance">
          <:metric label="Required checks" value="3" />
          <:metric label="Approval step" value="1" />
          <:metric label="Decision record" value="1" />
        </UI.Marketing.stats>

        <UI.Marketing.feature_split
          title="Review the request in context"
          description="Give reviewers the relevant revision, scope, and results before they make a decision."
        >
          <:media>
            <UI.Marketing.testimonial name="Release operator" role="Example workflow">
              “When the revision changed, the old approval became stale. I could see exactly what I needed to review again.”
            </UI.Marketing.testimonial>
          </:media>
        </UI.Marketing.feature_split>

        <UI.Marketing.pricing
          id="landing-plans"
          title="Plans for every release team"
          description="Example plans and prices."
        >
          <:plan name="Developer" price="Free">
            <ul>
              <li>One workspace</li><li>Local review runs</li>
            </ul>
            <UI.Navigation.link href="#landing-next" variant="secondary">See Developer</UI.Navigation.link>
          </:plan>
          <:plan name="Team" price="$29" interval="/ month" highlight>
            <ul>
              <li>Shared workspaces</li><li>Release history</li>
            </ul>
            <UI.Navigation.link href="#landing-next" variant="primary">See Team</UI.Navigation.link>
          </:plan>
          <:plan name="Enterprise" price="Contact us">
            <ul>
              <li>Custom approvals</li><li>Dedicated support</li>
            </ul>
            <UI.Navigation.link href="#landing-next" variant="secondary">See Enterprise</UI.Navigation.link>
          </:plan>
        </UI.Marketing.pricing>

        <UI.Marketing.section width="narrow" aria-label="Plan comparison">
          <UI.Marketing.comparison
            caption="Compare example plans"
            columns={["Developer", "Team", "Enterprise"]}
          >
            <:row label="Workspaces" values={["1", "10", "Custom"]} />
            <:row label="Release history" values={["Local", "Shared", "Shared"]} />
            <:row label="Support" values={["Community", "Email", "Dedicated"]} />
          </UI.Marketing.comparison>
        </UI.Marketing.section>

        <UI.Marketing.faq id="landing-faq" title="Frequently asked questions">
          <:question title="Who approves a release?">
            The host application chooses which users can approve a release. The review shows the requested action and revision.
          </:question>
          <:question title="What if the revision changes?">
            A change to the reviewed revision starts a new review. The old decision stays in the record.
          </:question>
          <:question title="Does the agent publish a release by itself?">
            The host application supplies its release policy and runs permitted actions.
          </:question>
        </UI.Marketing.faq>

        <UI.Marketing.call_to_action
          id="landing-next"
          title="See a release review in action"
          description="Open the example to review evidence and make a decision on a specific revision."
        >
          <:actions>
            <UI.Navigation.link
              patch={"/storybook/templates/agent_run_review?theme=#{@theme}"}
              variant="primary"
            >
              Open the release review
            </UI.Navigation.link>
          </:actions>
        </UI.Marketing.call_to_action>
      </main>

      <UI.Marketing.site_footer>
        <:brand>
          <strong>Release Desk</strong><p>Release review for Jido workflows.</p>
        </:brand>
        <:group label="Product">
          <ul>
            <li><UI.Navigation.link href="#landing-features">Features</UI.Navigation.link></li>
            <li><UI.Navigation.link href="#landing-plans">Plans</UI.Navigation.link></li>
            <li><UI.Navigation.link href={@pricing}>Compare plans</UI.Navigation.link></li>
            <li><UI.Navigation.link href={@about}>About &amp; Contact</UI.Navigation.link></li>
          </ul>
        </:group>
        <:group label="Resources">
          <ul>
            <li><UI.Navigation.link href="#landing-faq">FAQ</UI.Navigation.link></li>
            <li>
              <UI.Navigation.link patch={"/storybook/templates/release_journal?theme=#{@theme}"}>Release journal</UI.Navigation.link>
            </li>
            <li>
              <UI.Navigation.link patch={"/storybook/component_review?theme=#{@theme}"}>Component Review</UI.Navigation.link>
            </li>
          </ul>
        </:group>
        <:legal>Release Desk is an example built with Jidoka UI.</:legal>
      </UI.Marketing.site_footer>
    </div>
    """
  end

  defp release_preview(assigns) do
    ~H"""
    <div class="marketing-preview__product" aria-label="Example release review">
      <div class="marketing-preview__product-header">
        <strong>Release queue</strong>
        <UI.Badge.badge tone="warning">Needs review</UI.Badge.badge>
      </div>
      <UI.Layout.panel title="Publish Phoenix SDK 0.4.2" title_level="h3">
        <div class="marketing-preview__facts">
          <p><span>Target</span><strong>main</strong></p>
          <p><span>Revision</span><code>ac875b1</code></p>
          <p><span>Checks</span><strong>3 passed</strong></p>
        </div>
        <p>Review the package contents before publication.</p>
        <div class="jidoka-actions">
          <UI.Navigation.link href="#landing-next" variant="primary">Review release</UI.Navigation.link>
          <UI.Navigation.link href="#landing-features" variant="secondary">View evidence</UI.Navigation.link>
        </div>
      </UI.Layout.panel>
    </div>
    """
  end
end
