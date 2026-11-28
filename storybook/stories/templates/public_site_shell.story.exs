defmodule JidokaUIStorybook.PublicSiteShellStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Dialog, NavigationMenu}
  alias Phoenix.LiveView.JS

  @header_options [
    {"Standard", "standard"},
    {"Centered", "centered"},
    {"Split", "split"},
    {"Two levels", "two-level"}
  ]
  @footer_options [
    {"Simple", "simple"},
    {"Sitemap", "sitemap"},
    {"Newsletter", "newsletter"},
    {"Call to action", "cta"},
    {"Locale", "locale"},
    {"Company logos", "logos"}
  ]
  @banner_options [
    {"None", "none"},
    {"Information", "info"},
    {"Announcement", "announcement"},
    {"Launch", "launch"},
    {"Signup", "cta"}
  ]
  @locales [{"English", "en"}, {"Español", "es"}, {"Français", "fr"}]
  @taglines %{
    "en" => "Share your evidence and review a release with your team.",
    "es" => "Comparte las pruebas y revisa una entrega con tu equipo.",
    "fr" => "Partagez les preuves et examinez une version avec votre équipe."
  }
  @pages [
    {"Product overview", "/storybook/templates/marketing"},
    {"Plans and pricing", "/storybook/templates/marketing_pricing"},
    {"About and contact", "/storybook/templates/marketing_about"},
    {"Release journal", "/storybook/templates/release_journal"},
    {"Workspace access", "/storybook/templates/workspace_access"}
  ]

  def doc, do: "Try site navigation, footer arrangements, and optional announcements."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       header: "standard",
       footer: "simple",
       banner: "info",
       dismissed: false,
       locale: "en",
       query: "",
       search_open: false,
       subscriptions: %{}
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("header", %{"variant" => variant}, socket)
      when variant in ~w(standard centered split two-level),
      do: {:noreply, assign(socket, header: variant, query: "", search_open: false)}

  def handle_event("footer", %{"variant" => variant}, socket)
      when variant in ~w(simple sitemap newsletter cta locale logos),
      do: {:noreply, assign(socket, :footer, variant)}

  def handle_event("banner", %{"variant" => variant}, socket)
      when variant in ~w(none info announcement launch cta),
      do: {:noreply, assign(socket, banner: variant, dismissed: false)}

  def handle_event("dismiss-banner", _, socket), do: {:noreply, assign(socket, :dismissed, true)}

  def handle_event("language", %{"language" => language}, socket)
      when language in ~w(en es fr),
      do: {:noreply, assign(socket, :locale, language)}

  def handle_event("search", %{"query" => query}, socket) when is_binary(query),
    do: {:noreply, assign(socket, :query, String.slice(query, 0, 120))}

  def handle_event("search-open", %{"open" => open}, socket) when is_boolean(open),
    do: {:noreply, assign(socket, :search_open, open)}

  def handle_event("subscribe", %{"placement" => placement, "email" => value}, socket)
      when placement in ~w(banner footer) and is_binary(value) do
    email = String.trim(value)
    old = socket.assigns.subscriptions[placement]

    result =
      cond do
        !Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, email) -> :invalid
        old && old.address == email -> :existing
        true -> :ok
      end

    record = %{
      email: email,
      result: result,
      address: if(result == :ok, do: email, else: old && old.address)
    }

    {:noreply, update(socket, :subscriptions, &Map.put(&1, placement, record))}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    search_term = assigns.query |> String.trim() |> String.downcase()

    assigns =
      assign(assigns,
        header_options: @header_options,
        footer_options: @footer_options,
        banner_options: @banner_options,
        locales: @locales,
        tagline: Map.fetch!(@taglines, assigns.locale),
        search_term: search_term,
        results:
          Enum.filter(@pages, fn {title, _path} ->
            String.contains?(String.downcase(title), search_term)
          end)
      )

    ~H"""
    <div id="public-site-shell" class="jidoka-preview jidoka-stack">
      <UI.Layout.toolbar>
        <form id="public-header-form" phx-change="header">
          <UI.Field.input
            id="public-header-choice"
            name="variant"
            type="select"
            label="Header"
            value={@header}
            options={@header_options}
          />
        </form>
        <form id="public-footer-form" phx-change="footer">
          <UI.Field.input
            id="public-footer-choice"
            name="variant"
            type="select"
            label="Footer"
            value={@footer}
            options={@footer_options}
          />
        </form>
        <form id="public-banner-form" phx-change="banner">
          <UI.Field.input
            id="public-banner-choice"
            name="variant"
            type="select"
            label="Banner"
            value={@banner}
            options={@banner_options}
          />
        </form>
      </UI.Layout.toolbar>

      <div id="public-site-preview">
        <UI.Marketing.site_header id="public-header" variant={@header} skip_to="#public-main">
          <:brand><UI.Navigation.link href="#public-main">Release Desk</UI.Navigation.link></:brand>
          <:item href="#public-main" label="Overview" current />
          <:item href="/storybook/templates/marketing_pricing" label="Pricing" />
          <:menu :let={layout} :if={@header in ["split", "two-level"]}>
            <NavigationMenu.navigation_menu
              id={"public-resources-#{layout}"}
              aria-label="Product resources"
              align="start"
            >
              <:item label="Resources" value="resources">
                <div class="jidoka-stack">
                  <strong>Learn</strong>
                  <UI.Navigation.link href="/storybook/templates/release_journal">Release journal</UI.Navigation.link>
                  <UI.Navigation.link href="/storybook/templates/marketing_about">Contact the team</UI.Navigation.link>
                </div>
              </:item>
            </NavigationMenu.navigation_menu>
          </:menu>
          <:secondary :if={@header == "two-level"}>
            <UI.Navigation.nav label="Product pages">
              <:item>
                <UI.Navigation.link href="#public-main" current>Overview</UI.Navigation.link>
              </:item>
              <:item>
                <UI.Navigation.link href="/storybook/templates/release_journal">Updates</UI.Navigation.link>
              </:item>
              <:item>
                <UI.Navigation.link href="/storybook/templates/marketing_about">Support</UI.Navigation.link>
              </:item>
            </UI.Navigation.nav>
          </:secondary>
          <:actions>
            <.search_form
              :if={@header == "standard"}
              id="public-inline-search"
              query={@query}
              searched={@search_term != ""}
              results={@results}
            />
            <Dialog.dialog
              :if={@header != "standard"}
              id="public-search-dialog"
              class="jidoka-chat-panel"
              data-side="center"
              trigger_class="jidoka-button"
              open={@search_open}
              on_open_change="search-open"
            >
              <:trigger>Search</:trigger>
              <:title>Search the site</:title>
              <.search_form
                id="public-dialog-search"
                query={@query}
                searched={@search_term != ""}
                results={@results}
              />
              <:close>
                <UI.Button.button variant="secondary" data-close>Close search</UI.Button.button>
              </:close>
            </Dialog.dialog>
            <UI.Navigation.popover id="public-account" title="Account" align="end">
              <:trigger>Account</:trigger>
              <div class="jidoka-stack">
                <UI.Navigation.link href="/storybook/templates/workspace_access">Sign in</UI.Navigation.link>
                <UI.Navigation.link
                  :if={@header == "split"}
                  href="/storybook/templates/workspace_shell"
                >Open a workspace</UI.Navigation.link>
                <UI.Navigation.link
                  :if={@header == "split"}
                  href="/storybook/templates/marketing_about"
                >Help with access</UI.Navigation.link>
              </div>
            </UI.Navigation.popover>
          </:actions>
        </UI.Marketing.site_header>

        <UI.Marketing.announcement
          :if={@banner != "none" && !@dismissed}
          id="public-announcement"
          variant={@banner}
          aria-label="Site announcement"
        >
          <%= case @banner do %>
            <% "info" -> %>
              The release journal is available.
            <% "announcement" -> %>
              Registration is open for the next review workshop.
            <% "launch" -> %>
              Workspace previews open <time datetime="2026-12-04">December 4</time>.
            <% "cta" -> %>
              Get the next release update.
          <% end %>
          <:action>
            <.subscription_form
              :if={@banner == "cta"}
              placement="banner"
              subscription={@subscriptions["banner"]}
            />
            <UI.Navigation.link
              :if={@banner in ["info", "announcement", "launch"]}
              href="/storybook/templates/release_journal"
            >Read the release journal</UI.Navigation.link>
            <UI.Button.button
              :if={@banner != "info"}
              variant="quiet"
              phx-click={JS.push("dismiss-banner") |> JS.focus(to: "#public-banner-choice")}
            >Dismiss announcement</UI.Button.button>
          </:action>
        </UI.Marketing.announcement>

        <main id="public-main" tabindex="-1">
          <UI.Marketing.hero title="Release Desk">
            <:actions>
              <p lang={@locale}>{@tagline}</p>
              <UI.Navigation.link href="/storybook/templates/marketing" variant="primary">View the product</UI.Navigation.link>
            </:actions>
          </UI.Marketing.hero>
          <UI.Marketing.call_to_action
            :if={@footer == "cta"}
            title="Set up your review workspace"
            description="Choose how your team wants to review release evidence."
          >
            <:actions>
              <UI.Navigation.link href="/storybook/templates/workspace_access" variant="primary">Set up access</UI.Navigation.link>
            </:actions>
          </UI.Marketing.call_to_action>
        </main>

        <UI.Marketing.site_footer
          id="public-footer"
          variant={if @footer == "simple", do: "simple", else: "default"}
        >
          <:brand><UI.Navigation.link href="#public-main">Release Desk</UI.Navigation.link></:brand>
          <:group :if={@footer != "simple"} label="Product">
            <ul>
              <li>
                <UI.Navigation.link href="/storybook/templates/marketing_pricing">Pricing</UI.Navigation.link>
              </li>
              <li>
                <UI.Navigation.link href="/storybook/templates/release_journal">Release journal</UI.Navigation.link>
              </li>
            </ul>
          </:group>
          <:group :if={@footer == "sitemap"} label="Company">
            <ul>
              <li>
                <UI.Navigation.link href="/storybook/templates/marketing_about">About and contact</UI.Navigation.link>
              </li>
              <li>
                <UI.Navigation.link href="/storybook/templates/marketing_about#about-contact">Community updates</UI.Navigation.link>
              </li>
            </ul>
          </:group>
          <:group :if={@footer == "sitemap"} label="Community">
            <ul aria-label="Social links">
              <li>
                <UI.Navigation.link href="https://github.com/agentjido">Jido on GitHub</UI.Navigation.link>
              </li>
            </ul>
          </:group>
          <:group :if={@footer == "newsletter"} label="Release updates">
            <.subscription_form placement="footer" subscription={@subscriptions["footer"]} />
          </:group>
          <:group :if={@footer == "newsletter"} label="Find us">
            <address>21 Review Lane<br />Madison, WI</address>
          </:group>
          <:group :if={@footer == "locale"} label="Language">
            <form id="public-language" phx-change="language">
              <UI.Field.input
                id="public-language-choice"
                name="language"
                type="select"
                label="Site language"
                value={@locale}
                options={@locales}
              />
            </form>
          </:group>
          <:group :if={@footer == "logos"} label="With support from">
            <ul aria-label="Partner companies">
              <li><strong>North Record</strong></li><li><strong>Trace Studio</strong></li><li>
                <strong>Field Note</strong>
              </li>
            </ul>
          </:group>
          <:legal>
            <UI.Navigation.link href="/storybook/templates/marketing_about">Contact</UI.Navigation.link>
          </:legal>
        </UI.Marketing.site_footer>
      </div>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :query, :string, required: true
  attr :searched, :boolean, required: true
  attr :results, :list, required: true

  defp search_form(assigns) do
    ~H"""
    <div class="jidoka-stack">
      <form id={@id} role="search" phx-change="search" phx-submit="search">
        <UI.Field.input
          id={@id <> "-input"}
          name="query"
          type="search"
          label="Search pages"
          value={@query}
        />
      </form>
      <div :if={@searched}>
        <p :if={@results == []} role="status">No pages match.</p>
        <ul :if={@results != []} aria-label="Search results">
          <li :for={{label, path} <- @results}>
            <UI.Navigation.link href={path}>{label}</UI.Navigation.link>
          </li>
        </ul>
      </div>
    </div>
    """
  end

  attr :placement, :string, required: true
  attr :subscription, :map, default: nil

  defp subscription_form(assigns) do
    ~H"""
    <form id={"public-#{@placement}-signup"} phx-submit="subscribe" novalidate class="jidoka-stack">
      <input type="hidden" name="placement" value={@placement} />
      <UI.Field.input
        id={"public-#{@placement}-email"}
        name="email"
        type="email"
        label="Email address"
        autocomplete="email"
        value={@subscription && @subscription.email}
        errors={
          if @subscription && @subscription.result == :invalid, do: ["Enter a valid email address."]
        }
        required
      />
      <UI.Button.button type="submit">Subscribe</UI.Button.button>
      <span id={"public-#{@placement}-signup-result"} role="status" aria-atomic="true">
        <%= if @subscription do %>
          {case @subscription.result do
            :ok -> "You are on the sample list."
            :existing -> "This address is already on the sample list."
            :invalid -> nil
          end}
        <% end %>
      </span>
    </form>
    """
  end
end
