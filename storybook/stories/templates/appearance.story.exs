defmodule JidokaUIStorybook.AppearanceStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias JidokaUIStorybook.Catalog

  @modes [{"System", "system"}, {"Light", "light"}, {"Dark", "dark"}]
  @sizes [{"Default", "default"}, {"Compact", "compact"}]
  @palettes UI.Theme.palettes()
  @initial %{
    "mode" => "system",
    "palette" => UI.Theme.default_palette(),
    "density" => "default",
    "typography" => "default"
  }

  def doc, do: "Compare typography, density, palette and color mode with the same components."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, set_theme(socket, @initial)}

  @impl Phoenix.LiveView
  def handle_event(
        "appearance",
        %{
          "appearance" =>
            %{
              "mode" => mode,
              "palette" => palette,
              "density" => density,
              "typography" => typography
            } = preferences
        },
        socket
      )
      when mode in ~w(light dark system) and palette in @palettes and
             density in ~w(default compact) and typography in ~w(default compact) do
    {:noreply, set_theme(socket, preferences)}
  end

  def handle_event("appearance", _, socket), do: {:noreply, socket}

  defp set_theme(
         socket,
         %{"mode" => mode, "palette" => palette, "density" => density} = preferences
       ) do
    assign(socket,
      form: to_form(preferences, as: :appearance),
      mode: mode,
      palette: palette,
      density: density,
      modes: @modes,
      palettes: for({id, opts} <- Catalog.config(:themes), do: {opts[:name], to_string(id)}),
      typography: preferences["typography"],
      sizes: @sizes
    )
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview queue-preview jidoka-stack">
      <UI.Layout.page_header title="Appearance" />
      <.form for={@form} id="theme-settings" phx-change="appearance">
        <UI.Collection.filter_bar label="Preview appearance">
          <UI.Field.input field={@form[:mode]} type="select" label="Color mode" options={@modes} />
          <UI.Field.input field={@form[:palette]} type="select" label="Palette" options={@palettes} />
          <UI.Field.input field={@form[:density]} type="select" label="Density" options={@sizes} />
          <UI.Field.input
            field={@form[:typography]}
            type="select"
            label="Typography"
            options={@sizes}
          />
        </UI.Collection.filter_bar>
      </.form>
      <UI.Theme.scope
        id="theme-preview"
        mode={@mode}
        palette={@palette}
        density={@density}
        typography={@typography}
      >
        <UI.Layout.shell header_tone="contrast">
          <:brand><strong>Release desk</strong></:brand>
          <:actions><UI.Button.button variant="secondary">Team settings</UI.Button.button></:actions>
          <UI.Data.metric_group label="Release summary">
            <UI.Data.metric label="Checks due" value={3} variant="compact" href="#release-checks" />
            <UI.Data.metric label="Ready to publish" value={12} variant="compact" />
          </UI.Data.metric_group>
          <UI.Navigation.disclosure variant="section" id="release-checks">
            <:summary>Check coverage · One gap</:summary>
            <p>One repository is waiting for its latest check results.</p>
          </UI.Navigation.disclosure>
          <UI.Layout.split rail_label="Supporting evidence">
            <UI.Layout.panel title="Release readiness">
              <p>Review the remaining check before the team publishes this release.</p>
              <UI.Feedback.status_indicator state="ready" />
              <UI.Feedback.status_indicator state="warning" label="One check needs review" />
              <UI.Layout.toolbar>
                <UI.Button.button>Review checks</UI.Button.button>
                <UI.Button.button disabled>Publish</UI.Button.button>
              </UI.Layout.toolbar>
            </UI.Layout.panel>
            <:rail>
              <UI.Review.evidence_panel title="Coverage">
                <UI.Feedback.status_indicator state="stale" />
                <UI.Feedback.status_indicator state="unknown" />
              </UI.Review.evidence_panel>
            </:rail>
          </UI.Layout.split>
        </UI.Layout.shell>
      </UI.Theme.scope>
    </div>
    """
  end
end
