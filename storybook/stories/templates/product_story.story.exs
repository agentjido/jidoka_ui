defmodule JidokaUIStorybook.ProductStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Carousel, Scroller}
  import JidokaUIStorybook.Demo.ReleaseMedia

  @hero_options [
    {"Plain", "plain"},
    {"Illustration", "illustration"},
    {"Signup and video", "signup"},
    {"Cover", "cover"},
    {"Informational screenshot", "informational"},
    {"Video and action", "video"},
    {"Screenshot and actions", "screenshot"}
  ]
  @feature_options [
    {"List", "list"},
    {"Media and actions", "media"},
    {"Icons", "icons"},
    {"Cards", "cards"},
    {"Alternating", "alternate"},
    {"Comparison", "compare"}
  ]
  @content_options [
    {"Reading section", "reading"},
    {"Two columns", "columns"},
    {"Images", "images"},
    {"Video", "video"},
    {"Gallery", "gallery"}
  ]
  @features [
    {"Scope", "Name the revision and the permission needed for the change.", "✓"},
    {"Evidence", "Show check results and link the records behind each decision.", "≡"},
    {"History", "Keep timestamps and outcomes after the release is complete.", "↳"}
  ]
  @frames [
    {"before", "Ready for review",
     "The sample run is ready and the evidence checks are complete."},
    {"dialog", "Check the approval",
     "The confirmation shows the target, revision, and permission."},
    {"after", "Record the outcome",
     "The run shows the published checklist and a recorded approval."}
  ]

  def doc, do: "Choose hero, feature, and media arrangements for a product and its case studies."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       hero: "screenshot",
       features: "icons",
       content: "reading",
       signup: to_form(%{}, as: :updates),
       result: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("hero", %{"layout" => layout}, socket)
      when layout in ~w(plain illustration signup cover informational video screenshot),
      do: {:noreply, assign(socket, :hero, layout)}

  def handle_event("features", %{"layout" => layout}, socket)
      when layout in ~w(list media icons cards alternate compare),
      do: {:noreply, assign(socket, :features, layout)}

  def handle_event("content", %{"layout" => layout}, socket)
      when layout in ~w(reading columns images video gallery),
      do: {:noreply, assign(socket, :content, layout)}

  def handle_event("signup", %{"updates" => %{"email" => value}}, socket) when is_binary(value) do
    email = String.trim(value)

    if Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, email) do
      {:noreply,
       assign(socket,
         signup: to_form(%{"email" => email}, as: :updates),
         result: "You are on the sample list."
       )}
    else
      form =
        to_form(%{"email" => email},
          as: :updates,
          errors: [email: {"Enter a valid email address.", []}],
          action: :validate
        )

      {:noreply, assign(socket, signup: form, result: nil)}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        hero_options: @hero_options,
        feature_options: @feature_options,
        content_options: @content_options,
        feature_items: @features,
        frames: @frames
      )

    ~H"""
    <div id="product-story-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.toolbar>
        <form id="product-hero-form" phx-change="hero">
          <UI.Field.input
            id="product-hero-layout"
            name="layout"
            type="select"
            label="Hero"
            value={@hero}
            options={@hero_options}
          />
        </form>
        <form id="product-features-form" phx-change="features">
          <UI.Field.input
            id="product-features-layout"
            name="layout"
            type="select"
            label="Features"
            value={@features}
            options={@feature_options}
          />
        </form>
        <form id="product-content-form" phx-change="content">
          <UI.Field.input
            id="product-content-layout"
            name="layout"
            type="select"
            label="Content"
            value={@content}
            options={@content_options}
          />
        </form>
      </UI.Layout.toolbar>
      <main id="product-story-main">
        <UI.Marketing.hero
          id="product-story-hero"
          title="Review every release decision."
          description="Connect the checks, revision, and approval so your team can follow the result."
          variant={
            if @hero == "cover",
              do: "cover",
              else: if(@hero == "illustration", do: "centered", else: "split")
          }
        >
          <:actions>
            <UI.Marketing.signup_form
              :if={@hero == "signup"}
              id="product-hero-signup"
              for={@signup}
              on_submit="signup"
              novalidate
            >
              <:after_form><span role="status" aria-atomic="true">{@result}</span></:after_form>
            </UI.Marketing.signup_form>
            <UI.Navigation.link :if={@hero != "signup"} href="#product-cases" variant="primary">See a release story</UI.Navigation.link>
            <UI.Navigation.link
              :if={@hero in ["cover", "screenshot"]}
              href="/storybook/templates/agent_run_review"
              variant="secondary"
            >Try the review</UI.Navigation.link>
            <UI.Badge.badge :if={@hero == "informational"} tone="info">
              Includes approval history
            </UI.Badge.badge>
          </:actions>
          <:media :if={@hero != "plain"}>
            <.review_video :if={@hero in ["video", "signup"]} id="product-hero-video" />
            <UI.Marketing.media_frame
              :if={@hero == "illustration"}
              caption="A message passes through the replay flow before it reaches the review."
            >
              <img
                src="/preview/mailbox-replay-flow.png"
                width="640"
                height="280"
                alt="An illustrated mailbox replay workflow"
              />
            </UI.Marketing.media_frame>
            <UI.Marketing.media_frame
              :if={@hero in ["informational", "screenshot"]}
              caption="The run review puts the approval scope next to the evidence."
            >
              <.screenshot alt="Release review with checklist, evidence, and approval controls" />
            </UI.Marketing.media_frame>
            <.screenshot :if={@hero == "cover"} alt="" />
          </:media>
        </UI.Marketing.hero>

        <div id="product-features" data-layout={@features}>
          <UI.Marketing.section :if={@features == "list"} title="Controls for release teams">
            <ul>
              <li :for={{title, description, _symbol} <- @feature_items}>
                <strong>{title}</strong> {description}
              </li>
            </ul>
          </UI.Marketing.section>
          <UI.Marketing.feature_split
            :if={@features in ["media", "alternate"]}
            title="Review the evidence beside the change"
            media_position={if @features == "alternate", do: "start", else: "end"}
          >
            <ul>
              <li :for={{_title, description, _symbol} <- @feature_items}>{description}</li>
            </ul>
            <UI.Navigation.link href="/storybook/templates/operations_inspection" variant="secondary">Inspect the run</UI.Navigation.link>
            <:media>
              <UI.Marketing.media_frame caption="Checks and decision scope share the same view.">
                <.screenshot
                  stage="dialog"
                  alt="Approval dialog with the revision and required permission"
                />
              </UI.Marketing.media_frame>
            </:media>
          </UI.Marketing.feature_split>
          <UI.Marketing.feature_grid
            :if={@features in ["icons", "cards"]}
            title="Controls for release teams"
          >
            <:item
              :for={{title, description, symbol} <- @feature_items}
              title={title}
              description={description}
              icon={if @features == "icons", do: symbol}
            />
          </UI.Marketing.feature_grid>
          <UI.Marketing.section :if={@features == "compare"} title="Compare release review approaches">
            <div class="jidoka-marketing-grid">
              <UI.Marketing.spotlight_card
                title="Review by checklist"
                description="Use one approval that names the revision, scope, and expected effect."
              />
              <UI.Marketing.spotlight_card
                title="Review by evidence"
                description="Assign a reviewer who can inspect results and ask for missing records."
              />
            </div>
          </UI.Marketing.section>
        </div>

        <div id="product-content" data-layout={@content}>
          <UI.Marketing.section
            :if={@content in ["reading", "columns"]}
            title="A record of each release decision"
            description="Read the decision in the same context as the checks."
          >
            <div class={if @content == "columns", do: "jidoka-marketing-grid", else: "jidoka-stack"}>
              <UI.Marketing.prose>
                <h3>Before approval</h3><p>
                  Check the revision and inspect the evidence attached to the run.
                </p>
              </UI.Marketing.prose>
              <UI.Marketing.prose>
                <h3>After approval</h3><p>
                  Use the run history to see the result and the decision that produced it.
                </p>
              </UI.Marketing.prose>
            </div>
          </UI.Marketing.section>
          <UI.Marketing.section :if={@content == "video"} title="See the review">
            <.review_video id="product-content-video" />
          </UI.Marketing.section>
          <UI.Marketing.section :if={@content == "images"} title="Approval in three images">
            <Scroller.scroller id="product-media-rail">
              <div class="jidoka-product-media-rail">
                <UI.Marketing.media_frame :for={{stage, label, alt} <- @frames} caption={label}>
                  <.screenshot stage={stage} alt={alt} />
                </UI.Marketing.media_frame>
              </div>
            </Scroller.scroller>
          </UI.Marketing.section>
          <UI.Marketing.section :if={@content == "gallery"} title="Review gallery">
            <Carousel.carousel
              id="product-media-gallery"
              label="Review walkthrough"
              show_controls
              show_indicators
            >
              <:slide :for={{stage, label, alt} <- @frames} label={label}>
                <UI.Marketing.media_frame caption={label}>
                  <.screenshot stage={stage} alt={alt} />
                </UI.Marketing.media_frame>
              </:slide>
            </Carousel.carousel>
          </UI.Marketing.section>
        </div>

        <UI.Marketing.feature_split
          id="product-cases"
          title="How a release team made its review decision traceable"
          description="Follow the checklist revision, permission check, and saved approval from one sample release."
        >
          <UI.Navigation.link href="/storybook/templates/marketing_case_study" variant="primary">Read the case study</UI.Navigation.link>
          <:media>
            <UI.Marketing.media_frame caption="The final decision is recorded on the run.">
              <.screenshot stage="after" alt="The completed release shows the approval outcome" />
            </UI.Marketing.media_frame>
          </:media>
        </UI.Marketing.feature_split>
        <UI.Marketing.article_grid title="Explore more release workflows">
          <:article
            title="Review a checklist revision"
            href="/storybook/templates/marketing_case_study"
            description="Check a target and permission before approval."
          />
          <:article
            title="Trace an artifact back to the operation that published it"
            href="/storybook/templates/operations_inspection"
            description="Find a log entry, then open the attached evidence."
          />
          <:article
            title="Compare recent agent usage"
            href="/storybook/templates/agent_operations"
            description="Inspect the audit trail and view the usage table."
          />
        </UI.Marketing.article_grid>
      </main>
    </div>
    """
  end
end
