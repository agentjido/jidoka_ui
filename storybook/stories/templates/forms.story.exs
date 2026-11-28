defmodule JidokaUIStorybook.FormsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Native fields with LiveView form values and validation."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok, assign(socket, form: to_form(%{}, as: :preferences), saved?: false, errors: [])}
  end

  @impl Phoenix.LiveView
  def handle_event("save", %{"preferences" => params}, socket) do
    errors = if String.trim(params["query"]) == "", do: ["Enter a search phrase."], else: []

    {:noreply,
     assign(socket, form: to_form(params, as: :preferences), saved?: errors == [], errors: errors)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control">
      <UI.Layout.panel title="Review preferences" id="example-preferences">
        <.form for={@form} id="preferences-form" class="jidoka-stack" phx-submit="save">
          <UI.Field.input
            field={@form[:query]}
            label="Search cases"
            type="search"
            description="Use a repository or case title."
            errors={@errors}
          />
          <UI.Field.input
            field={@form[:scope]}
            type="select"
            label="Case scope"
            options={[{"All cases", "all"}, {"Ready to run", "ready"}, {"Decide next", "decide"}]}
          />
          <UI.Field.group label="Notifications">
            <UI.Field.input field={@form[:digest]} type="checkbox" label="Include a daily summary" />
            <UI.Field.input
              field={@form[:limit]}
              type="number"
              min="1"
              label="Maximum cases per summary"
            />
          </UI.Field.group>
          <UI.Field.group label="Summary frequency">
            <UI.Field.input
              id="frequency-daily"
              name={@form[:frequency].name}
              type="radio"
              value="daily"
              checked={@form[:frequency].value in [nil, "daily"]}
              label="Daily"
            />
            <UI.Field.input
              id="frequency-weekly"
              name={@form[:frequency].name}
              type="radio"
              value="weekly"
              checked={@form[:frequency].value == "weekly"}
              label="Weekly"
            />
          </UI.Field.group>
          <UI.Field.input field={@form[:note]} type="textarea" label="Review note" rows="3" />
          <UI.Layout.toolbar>
            <UI.Button.button type="submit">Save preferences</UI.Button.button>
          </UI.Layout.toolbar>
          <UI.Feedback.alert
            :if={@saved?}
            id="preferences-saved"
            tone="success"
            urgency="polite"
            dismissible
          >
            Sample preferences saved.
          </UI.Feedback.alert>
        </.form>
      </UI.Layout.panel>
    </div>
    """
  end
end
