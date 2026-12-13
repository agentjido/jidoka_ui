defmodule JidokaUIStorybook.InferenceStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Navigation
  alias Jidoka.UI.Chelekom.{NumberField, Select, Tabs}
  alias JidokaUIStorybook.Demo.InferencePicker
  alias JidokaUIStorybook.PageCatalog

  def doc, do: "Discover, test, and save an inference source with sample data."
  def extra_sources, do: ["../../lib/demo/inference_picker.ex", "../../lib/demo/inference.ex"]

  @impl Phoenix.LiveView
  def mount(_params, session, socket) do
    {:ok,
     assign(socket,
       theme: session["theme"],
       show_second_picker: false,
       tab: "source",
       limits: %{"concurrent" => "3", "queue" => "standard"},
       limits_revision: 0,
       limits_errors: []
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("select-tab", %{"value" => tab}, socket) when tab in ["source", "limits"],
    do: {:noreply, assign(socket, :tab, tab)}

  def handle_event("toggle-second-picker", _, socket),
    do: {:noreply, update(socket, :show_second_picker, &(!&1))}

  def handle_event("validate-limits", %{"limits" => limits}, socket) do
    errors =
      case Integer.parse(limits["concurrent"] || "") do
        {limit, ""} when limit in 1..10 -> []
        _ -> ["Enter a limit from 1 to 10."]
      end

    {:noreply, assign(socket, limits: limits, limits_errors: errors)}
  end

  def handle_event("reset-limits", _, socket) do
    {:noreply,
     socket
     |> assign(limits: %{"concurrent" => "3", "queue" => "standard"}, limits_errors: [])
     |> update(:limits_revision, &(&1 + 1))}
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview inference-preview">
      <Navigation.link href={
        PageCatalog.story_link("/storybook", "/blocks/application/inference_selector", @theme)
      }>
        Inference Selector block
      </Navigation.link>
      <Tabs.tabs id="inference-tabs" value={@tab} on_change="select-tab">
        <:tab value="source">Model source</:tab>
        <:tab value="limits">Run limits</:tab>
        <:panel value="source">
          <.live_component
            module={InferencePicker}
            id="inference-preview"
            form_name="inference"
            title="Inference"
          />
          <Jidoka.UI.Button.button
            id="inference-toggle-second"
            variant="quiet"
            phx-click="toggle-second-picker"
            aria-expanded={to_string(@show_second_picker)}
          >
            {if @show_second_picker, do: "Hide second picker", else: "Show second picker"}
          </Jidoka.UI.Button.button>
          <.live_component
            :if={@show_second_picker}
            module={InferencePicker}
            id="inference-secondary"
            form_name="secondary_inference"
            title="Secondary inference"
            show_heading={false}
          />
        </:panel>
        <:panel value="limits">
          <Jidoka.UI.Layout.panel title="Run limits">
            <form id="inference-limits" phx-change="validate-limits" class="jidoka-stack">
              <label for={"concurrent-#{@limits_revision}-input"}>Maximum concurrent runs</label>
              <NumberField.number_field
                id={"concurrent-#{@limits_revision}"}
                name="limits[concurrent]"
                value={number_value(@limits["concurrent"])}
                min={1}
                max={10}
              />
              <Jidoka.UI.Feedback.alert
                :if={@limits_errors != []}
                id="inference-limit-error"
                tone="danger"
              >
                {Enum.join(@limits_errors, " ")}
              </Jidoka.UI.Feedback.alert>
              <Select.select
                id={"queue-#{@limits_revision}"}
                name="limits[queue]"
                label="Queue"
                value={@limits["queue"]}
              >
                <:option value="standard">Standard</:option>
                <:option value="priority">Priority</:option>
              </Select.select>
              <div>
                <Jidoka.UI.Button.button variant="secondary" phx-click="reset-limits">Reset limits</Jidoka.UI.Button.button>
              </div>
            </form>
          </Jidoka.UI.Layout.panel>
        </:panel>
      </Tabs.tabs>
    </div>
    """
  end

  defp number_value(value) do
    case Integer.parse(value || "") do
      {number, ""} -> number
      _ -> nil
    end
  end
end
