defmodule JidokaUIStorybook.TrustCommunityStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Marquee, Rating, Tabs}

  @partners [
    {"North Record", "Review evidence with an operations team.",
     "/storybook/templates/marketing_case_study"},
    {"Trace Studio", "Find the files behind an operation.",
     "/storybook/templates/operations_inspection"},
    {"Field Note", "Plan a review with a small team.", "/storybook/templates/scheduling"}
  ]
  @people [
    {"Devon Soto", "Release reviewer", "DS", "Reviews changes to release and incident records."},
    {"Tao Martin", "Documentation", "TM",
     "Writes examples for teams that are new to review workflows."},
    {"Sam Lee", "Tool maintenance", "SL", "Maintains the sample operations tools."}
  ]
  @quotes [
    {"review", "Devon Soto", "Release reviewer",
     "I could see what the agent planned to publish before I approved the run."},
    {"docs", "Tao Martin", "Documentation",
     "The next reviewer can open the same evidence from the decision record."},
    {"ops", "Sam Lee", "Tool maintenance",
     "The run history points to the source files I need to check."}
  ]
  @event_tracks [{"Review", "review"}, {"Operations", "ops"}]
  @sessions [
    %{
      title: "Review one exact change",
      starts_at: ~U[2026-12-04 15:00:00Z],
      track: "Review",
      key: "review",
      speaker: "Devon Soto"
    },
    %{
      title: "Trace check output to a source",
      starts_at: ~U[2026-12-04 16:00:00Z],
      track: "Operations",
      key: "ops",
      speaker: "Sam Lee"
    },
    %{
      title: "Write the approval summary",
      starts_at: ~U[2026-12-04 17:30:00Z],
      track: "Review",
      key: "review",
      speaker: "Tao Martin"
    }
  ]
  @proof_options [
    {"Logo grid", "logos"},
    {"Partner details", "details"},
    {"Metrics", "metrics"},
    {"Statistic cards", "cards"},
    {"Statistics and action", "action"}
  ]
  @team_options [{"Cards", "cards"}, {"Contributor list", "list"}, {"Cards and action", "action"}]
  @quote_options [{"Quote", "quote"}, {"Cards", "cards"}, {"Tabs", "tabs"}, {"Grid", "grid"}]
  @schedule_options [
    {"Schedule", "schedule"},
    {"Speakers and sponsors", "speakers"},
    {"Tracks", "tracks"}
  ]

  def doc, do: "Combine customer proof, people, testimonials, and an event agenda."

  @impl Phoenix.LiveView
  def mount(_, _, socket),
    do:
      {:ok,
       assign(socket, proof: "logos", people: "cards", testimonial: "quote", schedule: "schedule")}

  @impl Phoenix.LiveView
  def handle_event("proof", %{"variant" => variant}, socket)
      when variant in ~w(logos details metrics cards action),
      do: {:noreply, assign(socket, :proof, variant)}

  def handle_event("people", %{"variant" => variant}, socket)
      when variant in ~w(cards list action),
      do: {:noreply, assign(socket, :people, variant)}

  def handle_event("testimonial", %{"variant" => variant}, socket)
      when variant in ~w(quote cards tabs grid),
      do: {:noreply, assign(socket, :testimonial, variant)}

  def handle_event("schedule", %{"variant" => variant}, socket)
      when variant in ~w(schedule speakers tracks),
      do: {:noreply, assign(socket, :schedule, variant)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        partners: @partners,
        team: @people,
        quotes: @quotes,
        sessions: @sessions,
        event_tracks: @event_tracks,
        proof_options: @proof_options,
        team_options: @team_options,
        quote_options: @quote_options,
        schedule_options: @schedule_options
      )

    ~H"""
    <div id="trust-community-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.toolbar>
        <.variant_choice
          id="community-proof"
          label="Customer proof"
          event="proof"
          value={@proof}
          options={@proof_options}
        />
        <.variant_choice
          id="community-people"
          label="Team layout"
          event="people"
          value={@people}
          options={@team_options}
        />
        <.variant_choice
          id="community-quotes"
          label="Testimonials"
          event="testimonial"
          value={@testimonial}
          options={@quote_options}
        />
        <.variant_choice
          id="community-schedule"
          label="Event layout"
          event="schedule"
          value={@schedule}
          options={@schedule_options}
        />
      </UI.Layout.toolbar>
      <main id="trust-community-main">
        <UI.Marketing.hero
          title="Learn with release teams"
          description="Explore sample reviews and meet the people who maintain the examples."
        >
          <:actions>
            <UI.Navigation.link href="#community-event" variant="primary">See the workshop schedule</UI.Navigation.link>
          </:actions>
        </UI.Marketing.hero>

        <div id="community-proof-example" data-variant={@proof}>
          <UI.Marketing.logo_cloud :if={@proof == "logos"} title="Community partners">
            <:logo :for={{name, _detail, href} <- @partners} name={name} href={href} />
          </UI.Marketing.logo_cloud>
          <UI.Marketing.section :if={@proof == "logos"} title="Partner names in motion">
            <div class="jidoka-marquee-motion">
              <label><input type="checkbox" /> Animate partner names</label>
              <Marquee.marquee>
                <UI.Badge.badge :for={{name, _detail, _href} <- @partners}>{name}</UI.Badge.badge>
              </Marquee.marquee>
            </div>
          </UI.Marketing.section>
          <UI.Marketing.feature_grid :if={@proof == "details"} title="How partners use the examples">
            <:item :for={{name, detail, href} <- @partners} title={name} description={detail}>
              <UI.Navigation.link href={href}>View the example</UI.Navigation.link>
            </:item>
          </UI.Marketing.feature_grid>
          <UI.Marketing.stats :if={@proof == "metrics"} title="What the sample workshop covers">
            <:metric label="Practice sessions" value="3" />
            <:metric label="Tracks" value="2" />
            <:metric label="Decision per review" value="1" />
          </UI.Marketing.stats>
          <UI.Marketing.feature_grid
            :if={@proof in ["cards", "action"]}
            title="Practice the review workflow"
          >
            <:item
              title="3 practice sessions"
              description="Work from a release review and two evidence exercises."
              icon={if @proof == "action", do: "✓"}
            />
            <:item
              title="2 tracks"
              description="Choose review or operations topics."
              icon={if @proof == "action", do: "≡"}
            />
            <:item
              title="1 decision record"
              description="Keep all of the evidence with the decision."
              icon={if @proof == "action", do: "↳"}
            >
              <UI.Navigation.link
                :if={@proof == "action"}
                href="/storybook/templates/marketing_case_study"
              >Open the case study</UI.Navigation.link>
            </:item>
          </UI.Marketing.feature_grid>
        </div>

        <UI.Marketing.people
          id="community-team-example"
          title="Meet the contributors"
          description="The sample team maintains examples for review and operations."
          variant={if @people == "list", do: "list", else: "grid"}
        >
          <:person
            :for={{name, role, initials, description} <- @team}
            name={name}
            role={role}
            initials={initials}
          >
            <p>{description}</p>
          </:person>
          <:actions :if={@people == "action"}>
            <UI.Navigation.link href="/storybook/templates/marketing_about" variant="secondary">Contact the team</UI.Navigation.link>
          </:actions>
        </UI.Marketing.people>

        <UI.Marketing.section
          id="community-testimonials"
          title="What reviewers said"
          data-variant={@testimonial}
        >
          <Tabs.tabs
            :if={@testimonial == "tabs"}
            id="community-reviewer-quotes"
            default_value="review"
          >
            <:tab :for={{key, name, _role, _quote} <- @quotes} value={key}>{name}</:tab>
            <:panel :for={{key, name, role, quote} <- @quotes} value={key}>
              <UI.Marketing.testimonial name={name} role={role}>{quote}</UI.Marketing.testimonial>
            </:panel>
          </Tabs.tabs>
          <div
            :if={@testimonial != "tabs"}
            class={if @testimonial == "grid", do: "jidoka-marketing-grid", else: "jidoka-stack"}
          >
            <UI.Marketing.testimonial
              :for={{_key, name, role, quote} <- shown_quotes(@quotes, @testimonial)}
              name={name}
              role={role}
            >
              {quote}
            </UI.Marketing.testimonial>
          </div>
          <div class="jidoka-stack">
            <Rating.rating id="community-rating" label="Sample workshop rating" value={4} readonly />
            <p>Sample rating: 4 of 5.</p>
          </div>
        </UI.Marketing.section>

        <div id="community-event" data-variant={@schedule}>
          <UI.Marketing.event_schedule
            :if={@schedule != "tracks"}
            id="community-workshop-schedule"
            title="Release review workshop"
            description="December 4. Session times show your local time zone."
          >
            <:session
              :for={session <- @sessions}
              title={session.title}
              starts_at={session.starts_at}
              track={session.track}
              speaker={session.speaker}
            />
          </UI.Marketing.event_schedule>
          <UI.Marketing.section :if={@schedule == "tracks"} title="Choose a workshop track">
            <Tabs.tabs id="community-event-tracks" default_value="review">
              <:tab :for={{label, key} <- @event_tracks} value={key}>{label}</:tab>
              <:panel :for={{label, key} <- @event_tracks} value={key}>
                <UI.Marketing.event_schedule
                  id={"community-track-#{key}"}
                  title={label <> " sessions"}
                  description="December 4. Times show your local time zone."
                >
                  <:session
                    :for={session <- Enum.filter(@sessions, &(&1.key == key))}
                    title={session.title}
                    starts_at={session.starts_at}
                    speaker={session.speaker}
                  />
                </UI.Marketing.event_schedule>
              </:panel>
            </Tabs.tabs>
          </UI.Marketing.section>
          <UI.Marketing.people
            :if={@schedule == "speakers"}
            id="community-workshop-speakers"
            title="Workshop speakers"
          >
            <:person
              :for={{name, role, initials, _description} <- @team}
              name={name}
              role={role}
              initials={initials}
            />
          </UI.Marketing.people>
          <UI.Marketing.logo_cloud :if={@schedule == "speakers"} title="Workshop sponsors">
            <:logo :for={{name, _detail, _href} <- @partners} name={name} />
          </UI.Marketing.logo_cloud>
        </div>
      </main>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :event, :string, required: true
  attr :value, :string, required: true
  attr :options, :list, required: true

  defp variant_choice(assigns) do
    ~H"""
    <form id={@id <> "-form"} phx-change={@event}>
      <UI.Field.input
        id={@id <> "-choice"}
        name="variant"
        type="select"
        label={@label}
        value={@value}
        options={@options}
      />
    </form>
    """
  end

  defp shown_quotes(quotes, "quote"), do: Enum.take(quotes, 1)
  defp shown_quotes(quotes, "cards"), do: Enum.take(quotes, 2)
  defp shown_quotes(quotes, _), do: quotes
end
