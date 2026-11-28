defmodule JidokaUIStorybook.MarketingCaseStudyStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  import JidokaUIStorybook.Demo.ReleaseMedia

  def doc,
    do:
      "Read a release case study, inspect the original sample, and see the fallback for missing media."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :fallback, false)}

  @impl Phoenix.LiveView
  def handle_event("toggle-media", _, socket), do: {:noreply, update(socket, :fallback, &(!&1))}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div id="release-case-study" class="marketing-preview">
      <UI.Marketing.site_header skip_to="#case-study-main">
        <:brand>
          <UI.Navigation.link href="/storybook/templates/product_story">Release Desk</UI.Navigation.link>
        </:brand>
        <:item href="#case-study-review" label="Review" />
        <:item href="#case-study-results" label="Result" />
      </UI.Marketing.site_header>
      <main id="case-study-main" tabindex="-1">
        <UI.Marketing.hero
          title="How a release team recorded the evidence behind a checklist approval"
          description="A sample workflow for a release review with named evidence and an explicit change boundary."
        >
          <:actions>
            <UI.Navigation.link href="#case-study-review" variant="secondary">See the review</UI.Navigation.link>
          </:actions>
          <:media>
            <UI.Marketing.media_frame caption="The release run shows the evidence and the current decision.">
              <.screenshot
                alt="Release run with evidence checks and approval information"
                fallback?={@fallback}
              />
            </UI.Marketing.media_frame>
          </:media>
        </UI.Marketing.hero>
        <UI.Marketing.section
          id="case-study-review"
          title="Review a specific revision"
          description="The team needed a record that identified the exact change under review."
        >
          <UI.Marketing.prose>
            <p>
              The run collects the artifact checks. The approval names the revision, the source, and the permission it requires.
            </p>
            <UI.Navigation.link href="/storybook/templates/agent_run_review">Open the interactive review</UI.Navigation.link>
          </UI.Marketing.prose>
          <UI.Button.button
            variant="quiet"
            phx-click="toggle-media"
            aria-pressed={to_string(@fallback)}
          >Show media fallback</UI.Button.button>
        </UI.Marketing.section>
        <UI.Marketing.feature_split
          id="case-study-results"
          title="Keep the result with the review"
          media_position="start"
        >
          <UI.Marketing.prose>
            <p>
              The run shows the published checklist and retains the approval context for later inspection.
            </p>
          </UI.Marketing.prose>
          <:media>
            <a
              href="/storybook/templates/operations_inspection"
              aria-label="Inspect the release evidence"
            >
              <UI.Marketing.media_frame caption="Open the run evidence.">
                <.screenshot stage="after" alt="The release review shows a complete decision" />
              </UI.Marketing.media_frame>
            </a>
          </:media>
        </UI.Marketing.feature_split>
        <UI.Marketing.call_to_action title="Start with a review that shows its evidence">
          <:actions>
            <UI.Navigation.link href="/storybook/templates/workspace_access" variant="primary">Set up workspace access</UI.Navigation.link>
          </:actions>
        </UI.Marketing.call_to_action>
      </main>
    </div>
    """
  end
end
