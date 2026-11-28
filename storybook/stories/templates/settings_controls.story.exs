defmodule JidokaUIStorybook.SettingsControlsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  @repositories [{"Tooling", "tooling"}, {"Runner", "runner"}, {"Rules", "rules"}]
  @models [{"Local model", "local"}, {"External model", "external"}]

  def doc,
    do: "Use a switch, segmented radios, searchable choices, and an error summary in a form."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    form =
      to_form(
        %{
          "name" => "",
          "schedule" => "daily",
          "enabled" => "true",
          "model" => "local",
          "repositories" => ["tooling"]
        },
        as: :settings
      )

    {:ok,
     assign(socket,
       form: form,
       error: nil,
       saved: nil,
       repositories: @repositories,
       models: @models
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("save", %{"settings" => %{"name" => name} = settings}, socket) do
    socket = assign(socket, :form, to_form(settings, as: :settings))

    if String.trim(name) == "" do
      {:noreply, assign(socket, error: "Enter a schedule name.", saved: nil)}
    else
      repos = Enum.join(Map.get(settings, "repositories", []), ", ")
      model = Map.get(settings, "model", "")
      enabled = Map.get(settings, "enabled", "false")

      message =
        "Saved #{name} · #{settings["schedule"]} · model #{model} · repositories #{repos} · enabled #{enabled}"

      {:noreply, assign(socket, error: nil, saved: message)}
    end
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview queue-preview jidoka-stack">
      <UI.Layout.page_header title="Scan settings" description="Configure a sample repository scan." />
      <.form for={@form} id="scan-settings" phx-submit="save" class="jidoka-stack">
        <UI.Controls.validation_summary id="scan-errors">
          <:error :if={@error} field_id="settings_name">{@error}</:error>
        </UI.Controls.validation_summary>
        <UI.Layout.panel title="Schedule">
          <div class="jidoka-stack">
            <UI.Field.input field={@form[:name]} label="Schedule name" errors={List.wrap(@error)} />
            <div class="jidoka-field">
              <span class="jidoka-field__label" aria-hidden="true">Run frequency</span>
              <UI.Controls.segmented_control
                id="scan-frequency"
                name={@form[:schedule].name}
                label="Run frequency"
                value={@form[:schedule].value}
                options={[{"Daily", "daily"}, {"Weekly", "weekly"}]}
              />
            </div>
            <UI.Controls.switch
              id="scan-enabled"
              name={@form[:enabled].name}
              label="Run scans on schedule"
              checked={@form[:enabled].value == "true"}
            />
          </div>
        </UI.Layout.panel>
        <UI.Layout.panel title="Scope">
          <div class="jidoka-stack">
            <UI.Controls.combobox
              id="scan-model"
              name={@form[:model].name}
              label="Model"
              value={@form[:model].value}
              options={@models}
              placeholder="Search models"
            />
            <UI.Controls.combobox
              id="scan-repos"
              name={@form[:repositories].name}
              label="Repositories"
              multiple
              value={@form[:repositories].value || []}
              options={@repositories}
              placeholder="Search repositories"
            />
          </div>
        </UI.Layout.panel>
        <UI.Layout.toolbar>
          <UI.Button.button type="submit">Save sample settings</UI.Button.button>
        </UI.Layout.toolbar>
      </.form>
      <UI.Feedback.alert :if={@saved} id="scan-saved" tone="success" urgency="polite">
        {@saved}
      </UI.Feedback.alert>
    </section>
    """
  end
end
