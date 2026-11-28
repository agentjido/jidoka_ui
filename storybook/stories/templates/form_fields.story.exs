defmodule JidokaUIStorybook.FormFieldsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Slider
  alias Phoenix.LiveView.JS

  @defaults %{
    "name" => "",
    "email" => "",
    "callback" => "https://example.test/run-reports",
    "phone" => "",
    "query" => "release checks",
    "instruction" => "",
    "limit" => "3",
    "access" => "team",
    "scope" => "current",
    "digest" => "false",
    "attach" => "false",
    "schedule" => "false",
    "delivery" => "email",
    "date" => "2026-11-27",
    "time" => "09:00",
    "threshold" => "50"
  }

  def doc,
    do: "Set up a review workspace with labeled fields, input actions, and host validation."

  @impl Phoenix.LiveView
  def mount(_, _, socket),
    do: {:ok, assign(socket, form: fields_form(@defaults), version: 1, saved: nil, pending: nil)}

  @impl Phoenix.LiveView
  def handle_event("reset", _, socket),
    do:
      {:noreply,
       socket
       |> assign(form: fields_form(@defaults), saved: nil, pending: nil)
       |> update(:version, &(&1 + 1))}

  def handle_event("save", %{"workspace" => params}, %{assigns: %{pending: nil}} = socket)
      when is_map(params) do
    values =
      for {key, value} <- params,
          is_binary(value),
          Map.has_key?(@defaults, key),
          into: @defaults,
          do: {key, value}

    errors =
      for {field, message} <- [
            {:name, "Enter a workspace name."},
            {:query, "Enter a search phrase."}
          ],
          String.trim(values[Atom.to_string(field)]) == "",
          do: {field, {message, []}}

    socket = assign(socket, form: fields_form(values, errors), saved: nil)

    if errors == [] do
      pending = make_ref()
      Process.send_after(self(), {:saved, pending, values}, 650)
      {:noreply, assign(socket, :pending, pending)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("save", _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:saved, pending, values}, %{assigns: %{pending: pending}} = socket),
    do: {:noreply, assign(socket, pending: nil, saved: values)}

  def handle_info({:saved, _, _}, socket), do: {:noreply, socket}

  defp fields_form(params, errors \\ []) do
    to_form(params, as: :workspace, errors: errors, action: if(errors != [], do: :validate))
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview jidoka-stack" id="form-fields-example">
      <UI.Layout.page_header
        title="Workspace form"
        description="Choose how the workspace finds and reports review runs."
      />
      <UI.Layout.panel title="Workspace details">
        <.form
          for={@form}
          id={"workspace-fields-form-#{@version}"}
          phx-submit="save"
          class="jidoka-stack"
        >
          <UI.Feedback.alert
            :if={@form.errors != []}
            id="workspace-form-errors"
            title="Check the form"
            tone="danger"
          >
            <ul>
              <li :for={{field, {message, _}} <- @form.errors}>
                <UI.Navigation.link
                  href={"##{@form[field].id}"}
                  phx-click={JS.focus(to: "##{@form[field].id}")}
                >{message}</UI.Navigation.link>
              </li>
            </ul>
          </UI.Feedback.alert>
          <UI.Field.group label="Contact information">
            <UI.Field.input field={@form[:name]} label="Workspace name" autocomplete="organization" />
            <UI.Field.input
              field={@form[:email]}
              type="email"
              label="Review email"
              autocomplete="email"
            />
            <UI.Field.input
              field={@form[:phone]}
              type="tel"
              label="Contact number"
              autocomplete="tel"
            />
            <UI.Field.input_group>
              <UI.Field.input field={@form[:callback]} type="url" label="Report URL" />
              <:suffix>
                <UI.Content.copy_button
                  id="workspace-sample-url"
                  text={@form[:callback].value}
                  input={@form[:callback].id}
                  label="Copy report URL"
                />
              </:suffix>
            </UI.Field.input_group>
            <UI.Field.password_input
              field={@form[:password]}
              id={"workspace-password-#{@version}"}
              label="Sample password"
              autocomplete="new-password"
            />
          </UI.Field.group>

          <UI.Field.group label="Review defaults">
            <UI.Field.input_group>
              <UI.Field.input
                field={@form[:query]}
                type="search"
                label="Default search"
                description="Use a keyword from the run title."
              />
              <:suffix>
                <UI.Field.clear_button
                  id="clear-default-search"
                  input={@form[:query].id}
                  label="Clear search"
                />
              </:suffix>
            </UI.Field.input_group>
            <UI.Field.input_group>
              <:prefix>Up to</:prefix>
              <UI.Field.input
                field={@form[:limit]}
                type="number"
                label="Concurrent runs"
                min="1"
                max="10"
              />
              <:suffix>runs</:suffix>
            </UI.Field.input_group>
            <UI.Field.input
              field={@form[:instruction]}
              type="textarea"
              label="Review instructions"
              rows="3"
            />
            <UI.Field.input
              id="workspace-origin"
              label="Workspace origin"
              value="Sample workspace"
              disabled
            />
            <UI.Field.input
              field={@form[:scope]}
              type="select"
              label="Review scope"
              options={[{"Current project", "current"}, {"All projects", "all"}]}
            />
          </UI.Field.group>

          <UI.Field.group label="Workspace access">
            <UI.Field.input
              id="workspace-access-team"
              name={@form[:access].name}
              value="team"
              checked={@form[:access].value == "team"}
              type="radio"
              label="Team workspace"
              description="Give current team members access."
              class="jidoka-choice-card"
            />
            <UI.Field.input
              id="workspace-access-private"
              name={@form[:access].name}
              value="private"
              checked={@form[:access].value == "private"}
              type="radio"
              label="Private workspace"
              description="Require an invitation."
              class="jidoka-choice-card"
            />
          </UI.Field.group>

          <UI.Field.group label="Reports">
            <UI.Field.input field={@form[:digest]} type="checkbox" label="Include a daily summary" />
            <UI.Field.input
              field={@form[:attach]}
              type="checkbox"
              label="Attach the review log"
              description="Include the latest completed run in the report."
              class="jidoka-choice-card"
            />
            <UI.Controls.switch
              id="workspace-schedule"
              name={@form[:schedule].name}
              label="Run checks on a schedule"
              checked={@form[:schedule].value == "true"}
            />
            <UI.Controls.segmented_control
              id="workspace-delivery"
              name={@form[:delivery].name}
              label="Report delivery"
              value={@form[:delivery].value}
              options={[{"Email", "email"}, {"Webhook", "webhook"}]}
            />
          </UI.Field.group>

          <UI.Field.group label="Schedule and threshold">
            <UI.Field.input field={@form[:date]} type="date" label="First report date" />
            <UI.Field.input field={@form[:time]} type="time" label="Report time" />
            <Slider.slider
              id="workspace-threshold"
              name={@form[:threshold].name}
              value={@form[:threshold].value}
              min={0}
              max={100}
              step={5}
              label="Warning threshold"
              thumb_labels={["Warning threshold"]}
              show_value
            />
          </UI.Field.group>

          <UI.Layout.toolbar class="jidoka-actions">
            <UI.Button.button type="submit" loading={@pending != nil} phx-disable-with="Saving…">{if @pending,
              do: "Saving…",
              else: "Save workspace"}</UI.Button.button>
            <UI.Button.button variant="secondary" phx-click="reset">Reset form</UI.Button.button>
          </UI.Layout.toolbar>
          <UI.Feedback.alert :if={@saved} id="workspace-form-result" tone="success" urgency="polite">
            Saved the sample workspace {@saved["name"]}.
            <UI.Data.facts>
              <:item label="Access">{@saved["access"]}</:item>
              <:item label="Review scope">{@saved["scope"]}</:item>
              <:item label="Daily summary">{@saved["digest"]}</:item>
              <:item label="Attach log">{@saved["attach"]}</:item>
              <:item label="Scheduled checks">{@saved["schedule"]}</:item>
              <:item label="Delivery">{@saved["delivery"]}</:item>
              <:item label="First report">{@saved["date"]} {@saved["time"]}</:item>
              <:item label="Warning threshold">{@saved["threshold"]}%</:item>
            </UI.Data.facts>
          </UI.Feedback.alert>
        </.form>
      </UI.Layout.panel>
    </section>
    """
  end
end
