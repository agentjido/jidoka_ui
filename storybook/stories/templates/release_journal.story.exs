defmodule JidokaUIStorybook.ReleaseJournalStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "An article and release notes made from Jidoka UI marketing components."

  @impl Phoenix.LiveView
  def mount(_params, session, socket), do: {:ok, assign(socket, :theme, session["theme"])}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="marketing-preview">
      <UI.Marketing.site_header skip_to="#journal-main">
        <:brand>
          <UI.Navigation.link patch={"/storybook/templates/marketing?theme=#{@theme}"}>Release Desk</UI.Navigation.link>
        </:brand>
        <:item href="#journal-main" label="Release journal" current />
        <:item href="#journal-releases" label="Release notes" />
      </UI.Marketing.site_header>

      <main id="journal-main" tabindex="-1">
        <UI.Marketing.section width="narrow" aria-label="Release guide">
          <article>
            <UI.Marketing.article_header
              title="Review the exact revision"
              description="Record the revision and its evidence before you ask a reviewer to approve an action."
              author="Release Desk team"
              published_on={~D[2026-11-26]}
              date_label="November 26, 2026"
            >
              <:navigation>
                <UI.Navigation.link href="#journal-releases">Release notes</UI.Navigation.link>
              </:navigation>
            </UI.Marketing.article_header>
            <UI.Marketing.prose>
              <h2>Prepare the request</h2>
              <p>
                List the target, revision, required checks, and action. Attach evidence that the reviewer can open.
              </p>
              <h2>Check the revision again</h2>
              <p>
                If a new revision arrives, update the evidence and ask for a new decision before the action runs.
              </p>
            </UI.Marketing.prose>
          </article>
          <UI.Marketing.article_navigation label="Related guides">
            <:previous
              title="Browse and inspect evidence"
              href={"/storybook/templates/browse_and_inspect?theme=#{@theme}"}
            />
            <:next
              title="Review the agent run"
              href={"/storybook/templates/agent_run_review?theme=#{@theme}"}
            />
          </UI.Marketing.article_navigation>
        </UI.Marketing.section>

        <UI.Marketing.release_notes id="journal-releases" title="Release notes">
          <:release
            id="release-0-4-0"
            version="0.4.0"
            published_on={~D[2026-11-26]}
            date_label="November 26, 2026"
            title="Review queues"
          >
            <p>Group pending requests by target environment.</p>
          </:release>
          <:release
            id="release-0-3-0"
            version="0.3.0"
            published_on={~D[2026-11-19]}
            title="Revision checks"
          >
            <p>Show when the source revision changes during a review.</p>
          </:release>
        </UI.Marketing.release_notes>
      </main>

      <UI.Marketing.site_footer>
        <:brand>Release Desk</:brand>
        <:group label="Explore">
          <ul>
            <li>
              <UI.Navigation.link patch={"/storybook/templates/marketing?theme=#{@theme}"}>Product overview</UI.Navigation.link>
            </li>
          </ul>
        </:group>
      </UI.Marketing.site_footer>
    </div>
    """
  end
end
