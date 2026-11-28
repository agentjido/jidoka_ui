defmodule JidokaUIStorybook.MarketingSubscriptionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Field, Marketing, Navigation}
  alias Jidoka.UI.Chelekom.Dialog
  alias JidokaUIStorybook.Demo.ReleaseMedia

  def doc, do: "Place one newsletter form inline, in a card, or in a dialog."
  def extra_sources, do: ["../../lib/demo/release_media.ex"]

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       placement: "inline",
       cta: "default",
       form: to_form(%{}, as: :newsletter),
       confirmed: MapSet.new(),
       pending: nil,
       message: nil,
       paused?: false,
       open?: false
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("signup-placement", %{"view" => view}, socket)
      when view in ~w(inline card dialog),
      do: {:noreply, assign(socket, placement: view, open?: false)}

  def handle_event("signup-cta", %{"view" => view}, socket) when view in ~w(default image cards),
    do: {:noreply, assign(socket, :cta, view)}

  def handle_event("signup-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :open?, open?)}

  def handle_event("signup-pause", _, socket),
    do: {:noreply, update(socket, :paused?, &(!&1))}

  def handle_event("subscribe", _, %{assigns: %{paused?: true}} = socket), do: {:noreply, socket}

  def handle_event("subscribe", _, %{assigns: %{pending: email}} = socket) when is_binary(email),
    do: {:noreply, socket}

  def handle_event("subscribe", %{"newsletter" => %{"email" => email}}, socket) do
    email = email |> String.trim() |> String.downcase()
    params = %{"email" => email}

    socket =
      cond do
        !Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, email) ->
          errors = [email: {"Enter a valid email address.", []}]

          assign(socket,
            form: to_form(params, as: :newsletter, errors: errors, action: :validate),
            message: nil
          )

        MapSet.member?(socket.assigns.confirmed, email) ->
          assign(socket,
            form: to_form(params, as: :newsletter),
            message: "This address already receives release notes."
          )

        true ->
          Process.send_after(self(), {:subscribe, email}, 750)
          assign(socket, form: to_form(params, as: :newsletter), pending: email, message: nil)
      end

    {:noreply, socket}
  end

  @impl Phoenix.LiveView
  def handle_info({:subscribe, email}, %{assigns: %{pending: email}} = socket) do
    {:noreply,
     socket
     |> update(:confirmed, &MapSet.put(&1, email))
     |> assign(pending: nil, message: "You are subscribed to the sample release notes.")}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="marketing-preview">
      <Marketing.site_header skip_to="#subscription-main">
        <:brand>
          <Navigation.link href="/storybook/templates/marketing">Release Desk</Navigation.link>
        </:brand>
        <:item href="/storybook/templates/marketing_pricing" label="Pricing" />
        <:item href="/storybook/templates/marketing_about#about-contact" label="Contact" />
      </Marketing.site_header>
      <main id="subscription-main" tabindex="-1">
        <Marketing.hero
          title="Release Desk updates"
          description="Read what changed and try one release workflow each month."
        />
        <Marketing.section title="Choose a signup placement">
          <div class="jidoka-marketing-actions">
            <form phx-change="signup-placement">
              <Field.input
                id="newsletter-placement"
                name="view"
                label="Signup placement"
                type="select"
                value={@placement}
                options={[{"Inline", "inline"}, {"Card", "card"}, {"Dialog", "dialog"}]}
              />
            </form>
            <form phx-change="signup-cta">
              <Field.input
                id="newsletter-cta"
                name="view"
                label="Action layout"
                type="select"
                value={@cta}
                options={[{"Default", "default"}, {"Image", "image"}, {"Detail cards", "cards"}]}
              />
            </form>
            <Button.button
              variant="secondary"
              phx-click="signup-pause"
              aria-pressed={to_string(@paused?)}
            >Pause signup</Button.button>
          </div>
        </Marketing.section>
        <Marketing.section id="newsletter-signup" title="Get release notes" tone="muted">
          <div
            :if={@placement in ~w(inline card)}
            class={@placement == "card" && "jidoka-marketing-card"}
          >
            <p :if={@placement == "card"}>One email each month, with links to the release journal.</p>
            <.signup
              id={"newsletter-#{@placement}"}
              form={@form}
              busy={!!@pending}
              disabled={@paused?}
              message={@message}
            />
          </div>
          <Dialog.dialog
            :if={@placement == "dialog"}
            id="newsletter-dialog"
            class="jidoka-chat-panel"
            data-side="center"
            open={@open?}
            on_open_change="signup-open"
            trigger_class="jidoka-button"
          >
            <:trigger>Open email signup</:trigger>
            <:title>Subscribe to release notes</:title>
            <.signup
              id="newsletter-dialog-form"
              form={@form}
              busy={!!@pending}
              disabled={@paused?}
              message={@message}
            />
            <:close>
              <Button.button variant="secondary" data-close>Close signup</Button.button>
            </:close>
          </Dialog.dialog>
        </Marketing.section>
        <Marketing.call_to_action :if={@cta == "default"} title="See what changed in Release Desk">
          <:actions>
            <Navigation.link href="/storybook/templates/release_journal" variant="primary">Read the release journal</Navigation.link>
          </:actions>
        </Marketing.call_to_action>
        <Marketing.feature_split :if={@cta == "image"} title="Review a change with its evidence">
          <:media><ReleaseMedia.screenshot alt="Sample release run with review evidence" /></:media>
          <Navigation.link href="/storybook/templates/agent_run_review" variant="primary">Try the release review</Navigation.link>
        </Marketing.feature_split>
        <Marketing.feature_grid :if={@cta == "cards"} title="Choose your next step">
          <:item title="Review a change" icon="✓">
            <Navigation.link href="/storybook/templates/agent_run_review">Inspect a sample run</Navigation.link>
          </:item>
          <:item title="Ask about setup" icon="?">
            <Navigation.link href="/storybook/templates/marketing_about#about-contact">Contact the team</Navigation.link>
          </:item>
        </Marketing.feature_grid>
      </main>
    </div>
    """
  end

  defp signup(assigns) do
    ~H"""
    <Marketing.signup_form
      id={@id}
      for={@form}
      on_submit="subscribe"
      busy={@busy}
      disabled={@disabled}
    >
      <:after_form>
        <p role="status">{if(@busy, do: "Subscribing…", else: @message)}</p>
        <p :if={@disabled}>Signup is paused.</p>
      </:after_form>
    </Marketing.signup_form>
    """
  end
end
