defmodule JidokaUIStorybook.PublicRecoveryStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Content, Feedback, Field, Marketing, Navigation}
  alias Jidoka.UI.Chelekom.Dialog
  alias JidokaUIStorybook.Demo.ReleaseMedia

  def doc, do: "Select a public fallback and show a useful next step for each result."
  def extra_sources, do: ["../../lib/demo/release_media.ex"]

  @pages [
    {"404 · Default", "missing"},
    {"404 · Search", "search"},
    {"404 · Illustration", "missing-art"},
    {"500 · Compact", "error"},
    {"500 · Illustration", "error-art"},
    {"Maintenance · Default", "service"},
    {"Maintenance · Logo", "service-logo"},
    {"Maintenance · Illustration", "service-art"}
  ]
  @contacts [
    {"Release Desk home", "/storybook/templates/marketing"},
    {"Release Journal", "/storybook/templates/release_journal"},
    {"Help center", "/storybook/templates/marketing_about#about-help"}
  ]

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       page: "missing",
       lang: "en",
       query: "",
       searched?: false,
       results: @contacts,
       service: :waiting,
       attempts: 0,
       notice?: true,
       consent: "banner",
       preferences?: false,
       analytics?: false,
       remember?: false,
       saved: nil,
       popup: "default",
       popup?: false,
       survey: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("select-fallback", %{"page" => page}, socket)
      when page in ~w(missing search missing-art error error-art service service-logo service-art),
      do: {:noreply, assign(socket, :page, page)}

  def handle_event("select-recovery-language", %{"lang" => lang}, socket) when lang in ~w(en de),
    do: {:noreply, assign(socket, :lang, lang)}

  def handle_event("search-public-help", %{"q" => query}, socket) do
    term = query |> String.trim() |> String.downcase()

    results =
      Enum.filter(@contacts, fn {label, _} -> String.contains?(String.downcase(label), term) end)

    {:noreply, assign(socket, query: query, results: results, searched?: true)}
  end

  def handle_event("check-service", _, %{assigns: %{service: state}} = socket)
      when state in [:waiting, :failed] do
    Process.send_after(self(), :checked, 550)
    {:noreply, socket |> assign(service: :checking) |> update(:attempts, &(&1 + 1))}
  end

  def handle_event("check-service", _, socket), do: {:noreply, socket}

  def handle_event("dismiss-public-notice", _, socket),
    do: {:noreply, assign(socket, :notice?, false)}

  def handle_event("consent-placement", %{"consent" => consent}, socket)
      when consent in ~w(banner popup),
      do: {:noreply, assign(socket, consent: consent, saved: nil)}

  def handle_event("preference-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :preferences?, open?)}

  def handle_event("essential-only", _, socket),
    do:
      {:noreply,
       assign(socket,
         analytics?: false,
         remember?: false,
         saved: "Essential cookies only.",
         preferences?: false
       )}

  def handle_event("save-preferences", params, socket) do
    analytics? = params["analytics"] == "true"
    remember? = params["remember"] == "true"

    label =
      if remember?,
        do: "Preferences saved for the sample retention period.",
        else: "Preferences saved for this visit."

    {:noreply,
     assign(socket,
       analytics?: analytics?,
       remember?: remember?,
       saved: label,
       preferences?: false
     )}
  end

  def handle_event("popup-layout", %{"popup" => popup}, socket)
      when popup in ~w(default campaign survey),
      do: {:noreply, assign(socket, popup: popup, popup?: false)}

  def handle_event("popup-open", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :popup?, open?)}

  def handle_event("send-survey", %{"useful" => value}, socket) when value in ~w(yes no),
    do: {:noreply, assign(socket, :survey, "Your sample response was recorded.")}

  @impl Phoenix.LiveView
  def handle_info(:checked, socket),
    do:
      {:noreply,
       assign(socket, :service, if(socket.assigns.attempts == 1, do: :failed, else: :ready))}

  @impl Phoenix.LiveView
  def render(assigns) do
    {title, description} = recovery_copy(assigns.page, assigns.lang)

    assigns =
      assign(assigns, title: title, description: description, pages: @pages, links: @contacts)

    ~H"""
    <div id="public-recovery-example" class="marketing-preview">
      <Marketing.site_header skip_to="#public-recovery-main">
        <:brand>
          <Navigation.link href="/storybook/templates/marketing">Release Desk</Navigation.link>
        </:brand>
        <:item href="/storybook/templates/marketing_about#about-help" label="Help center" />
      </Marketing.site_header>
      <Marketing.announcement :if={@notice?} variant="announcement">
        A release check may take longer during scheduled service.
        <:action>
          <Button.button variant="quiet" phx-click="dismiss-public-notice">Dismiss service notice</Button.button>
        </:action>
      </Marketing.announcement>
      <main id="public-recovery-main" tabindex="-1">
        <Marketing.section title="Public fallback examples">
          <div class="jidoka-marketing-actions">
            <form phx-change="select-fallback">
              <Field.input
                id="public-result"
                name="page"
                label="Host result"
                type="select"
                value={@page}
                options={@pages}
              />
            </form>
            <form phx-change="select-recovery-language">
              <Field.input
                id="public-recovery-language"
                name="lang"
                label="Message language"
                type="select"
                value={@lang}
                options={[{"English", "en"}, {"Deutsch", "de"}]}
              />
            </form>
          </div>
        </Marketing.section>
        <p :if={@page == "service-logo"} class="jidoka-marketing-width">
          <strong>Release Desk</strong>
        </p>
        <Marketing.recovery
          id="public-recovery-message"
          title={@title}
          description={@description}
          compact={@page == "error"}
          lang={@lang}
        >
          <:illustration :if={@page in ~w(missing-art error-art service-art)}>
            <ReleaseMedia.screenshot stage="before" alt="Release Desk run ready for review" />
          </:illustration>
          <:actions>
            <Navigation.link href="/storybook/templates/marketing" variant="primary">Return home</Navigation.link>
            <Navigation.link
              :if={@page in ~w(error error-art service service-logo service-art)}
              href="#public-service-status"
              variant="secondary"
            >See service status</Navigation.link>
            <Navigation.link
              :if={@page in ~w(missing missing-art)}
              href="/storybook/templates/marketing_about#about-help"
              variant="secondary"
            >Open help</Navigation.link>
          </:actions>
        </Marketing.recovery>
        <Marketing.section :if={@page == "search"} title="Find a page" tone="muted">
          <form phx-submit="search-public-help" class="jidoka-marketing-actions">
            <Field.input
              id="public-missing-query"
              type="search"
              name="q"
              value={@query}
              label="Find a help page"
            />
            <Button.button type="submit">Search help</Button.button>
          </form>
          <p :if={@searched?} role="status">{length(@results)} matching pages</p>
          <ul class="jidoka-marketing-grid jidoka-feature-grid">
            <li :for={{label, href} <- @results} class="jidoka-marketing-card">
              <Navigation.link href={href}>{label}</Navigation.link>
            </li>
            <li :if={@results == []} class="jidoka-marketing-card">
              <Navigation.link href="/storybook/templates/marketing_about#about-contact">Ask for help</Navigation.link>
            </li>
          </ul>
        </Marketing.section>
        <Marketing.section
          :if={@page in ~w(error error-art service service-logo service-art)}
          id="public-service-status"
          title="Service status"
          tone="muted"
          width="narrow"
        >
          <p :if={@page in ~w(service service-logo service-art)}>
            Expected service return
            <Content.local_time id="public-service-time" value={~U[2026-12-04 18:00:00Z]} show_zone />.
          </p>
          <Feedback.progress
            :if={@service != :ready}
            id="public-service-progress"
            label="Sample maintenance progress"
            value={65}
          />
          <p role="status">{status_copy(@service)}</p>
          <Button.button
            id="public-check-status"
            phx-click="check-service"
            aria-disabled={to_string(@service in [:checking, :ready])}
          >
            {if @service == :failed, do: "Retry status check", else: "Check status"}
          </Button.button>
        </Marketing.section>
        <Marketing.section title="Public notices" id="public-notices">
          <div class="jidoka-marketing-actions">
            <form phx-change="consent-placement">
              <Field.input
                id="public-consent-layout"
                name="consent"
                label="Consent placement"
                type="select"
                value={@consent}
                options={[{"Banner", "banner"}, {"Popup", "popup"}]}
              />
            </form>
            <form phx-change="popup-layout">
              <Field.input
                id="public-popup-layout"
                name="popup"
                label="Popup content"
                type="select"
                value={@popup}
                options={[
                  {"Service notice", "default"},
                  {"Promotion", "campaign"},
                  {"Survey", "survey"}
                ]}
              />
            </form>
            <Dialog.dialog
              id="public-popup"
              class="jidoka-chat-panel"
              data-side="center"
              open={@popup?}
              on_open_change="popup-open"
              trigger_class="jidoka-button"
            >
              <:trigger>Open notice</:trigger>
              <:title>{popup_title(@popup)}</:title>
              <div class="jidoka-stack">
                <p :if={@popup == "default"}>The release workshop starts at 15:00 UTC.</p>
                <Navigation.link
                  :if={@popup == "campaign"}
                  href="/storybook/templates/trust_community#community-event"
                  variant="primary"
                >See the workshop schedule</Navigation.link>
                <form :if={@popup == "survey"} phx-submit="send-survey" class="jidoka-stack">
                  <Field.input
                    id="recovery-survey"
                    type="select"
                    name="useful"
                    label="Did this page help?"
                    value="yes"
                    options={[{"Yes", "yes"}, {"No", "no"}]}
                  />
                  <Button.button type="submit">Send response</Button.button>
                  <p role="status">{@survey}</p>
                </form>
              </div>
              <:close>
                <Button.button variant="secondary" data-close>Close notice</Button.button>
              </:close>
            </Dialog.dialog>
          </div>
          <div
            id="public-consent"
            class={["jidoka-marketing-card", @consent == "popup" && "jidoka-consent-popup"]}
            data-placement={@consent}
          >
            <h3>
              {if @consent == "banner", do: "Cookie notice", else: "Review your cookie choices"}
            </h3>
            <p :if={!@saved}>
              Essential cookies keep the site available. Choose whether to allow sample analytics.
            </p>
            <p role="status">{@saved}</p>
            <div class="jidoka-marketing-actions">
              <Button.button :if={!@saved} variant="secondary" phx-click="essential-only">Essential only</Button.button>
              <Dialog.dialog
                id="public-preferences"
                class="jidoka-chat-panel"
                data-side="center"
                open={@preferences?}
                on_open_change="preference-open"
                trigger_class="jidoka-button"
              >
                <:trigger>Cookie preferences</:trigger>
                <:title>Cookie preferences</:title>
                <form phx-submit="save-preferences" class="jidoka-stack">
                  <Field.input
                    id="public-essential"
                    type="checkbox"
                    name="essential"
                    label="Essential cookies"
                    value={true}
                    disabled
                  />
                  <Field.input
                    id="public-analytics"
                    type="checkbox"
                    name="analytics"
                    label="Sample analytics"
                    value={@analytics?}
                  />
                  <Field.input
                    id="public-save-choice"
                    type="checkbox"
                    name="remember"
                    label="Remember my choice for 30 days"
                    value={@remember?}
                  />
                  <Button.button type="submit">Save preferences</Button.button>
                </form>
                <:close><Button.button variant="secondary" data-close>Cancel</Button.button></:close>
              </Dialog.dialog>
            </div>
          </div>
        </Marketing.section>
      </main>
    </div>
    """
  end

  defp recovery_copy(page, "de") when page in ~w(missing search missing-art),
    do:
      {"Die angeforderte Seite konnte nicht gefunden werden",
       "Überprüfen Sie die Seitenadresse oder öffnen Sie das Hilfezentrum für weitere Informationen."}

  defp recovery_copy(page, "de") when page in ~w(error error-art),
    do:
      {"Beim Laden dieser Seite ist ein unerwarteter Fehler aufgetreten",
       "Prüfen Sie den aktuellen Dienststatus oder versuchen Sie es später erneut."}

  defp recovery_copy(_page, "de"),
    do:
      {"Geplante Wartungsarbeiten für den Freigabedienst",
       "Prüfen Sie den Dienststatus für die voraussichtliche Wiederherstellungszeit."}

  defp recovery_copy(page, "en") when page in ~w(missing search missing-art),
    do: {"Page unavailable", "Check the address or find the page in the help center."}

  defp recovery_copy(page, "en") when page in ~w(error error-art),
    do: {"We could not load this page", "Check the service status and try again."}

  defp recovery_copy(_page, "en"),
    do: {"Scheduled maintenance", "The release service is temporarily unavailable."}

  defp status_copy(:waiting), do: "The scheduled release service check has started."
  defp status_copy(:checking), do: "Checking service…"
  defp status_copy(:failed), do: "The status check did not respond. Try again."
  defp status_copy(:ready), do: "The release service is available."

  defp popup_title("default"), do: "Workshop reminder"
  defp popup_title("campaign"), do: "Join the release review workshop"
  defp popup_title("survey"), do: "Tell us about this page"
end
