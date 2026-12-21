defmodule Northline.InferenceSettings do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [start_async: 3]
  alias Jidoka.UI
  alias Jidoka.UI.Inference
  alias Northline.{InferenceInventory, Settings}

  @limit_defaults %{"concurrent" => "3", "queue" => "standard"}
  @queues [{"Standard", "standard"}, {"Priority", "priority"}]

  def initial_state do
    sources = InferenceInventory.sources()
    saved = InferenceInventory.initial_selection()

    %{
      sources: sources,
      saved: saved,
      draft: Inference.form_params(sources, saved),
      scan_scenario: "available",
      write_scenario: "success",
      busy: nil,
      scan_error: nil,
      error: nil,
      result: nil,
      message: nil,
      limits: @limit_defaults,
      limits_draft: @limit_defaults,
      limits_errors: [],
      limits_message: nil
    }
  end

  def event(
        "inference-scenario",
        %{"scan" => scan, "write" => write},
        %{assigns: %{inference: %{busy: nil}}} = socket
      )
      when scan in ~w(available failure) and write in ~w(success failure) do
    change(socket, scan_scenario: scan, write_scenario: write)
  end

  def event("inference-scan", _, %{assigns: %{inference: %{busy: nil} = state}} = socket) do
    socket
    |> change(busy: :scan, scan_error: nil, error: nil, message: nil)
    |> start_async({:inference, :scan}, fn ->
      sample(fn -> InferenceInventory.scan(state.scan_scenario) end)
    end)
  end

  def event(
        "inference-change",
        %{"inference" => params},
        %{assigns: %{inference: %{busy: nil} = state}} = socket
      ) do
    params = Map.take(params, ~w(source_id model_id reasoning_effort))

    params =
      cond do
        params["source_id"] != state.draft["source_id"] ->
          Map.take(params, ["source_id"])

        (params["model_id"] || "") != (state.draft["model_id"] || "") ->
          Map.delete(params, "reasoning_effort")

        true ->
          params
      end

    change(socket, draft: params, result: nil, error: nil, message: nil)
  end

  def event(
        "inference-submit",
        %{"inference" => params} = event,
        %{assigns: %{inference: %{busy: nil} = state}} = socket
      ) do
    params = Map.take(params, ~w(source_id model_id reasoning_effort))

    case {Map.get(event, "intent", "save"), Inference.selection(state.sources, params)} do
      {"test", {:ok, selection}} ->
        socket
        |> change(draft: params, busy: :test, result: nil, error: nil, message: nil)
        |> start_async({:inference, :test}, fn ->
          sample(fn -> InferenceInventory.probe(selection, state.sources) end)
        end)

      {"save", {:ok, selection}} ->
        result =
          if Inference.selection(state.sources, state.draft) == {:ok, selection}, do: state.result

        write(
          change(socket, draft: params, result: result),
          :save,
          selection,
          state.write_scenario
        )

      {_intent, _result} ->
        change(socket,
          draft: params,
          result: nil,
          message: nil,
          error: "Check the source, model, and reasoning effort."
        )
    end
  end

  def event(
        "inference-clear",
        _,
        %{assigns: %{inference: %{busy: nil, saved: saved} = state}} = socket
      )
      when not is_nil(saved) do
    write(socket, :clear, nil, state.write_scenario)
  end

  def event("limits-change", %{"limits" => limits}, socket) do
    change(socket, limits_draft: limit_fields(limits), limits_errors: [], limits_message: nil)
  end

  def event("limits-save", %{"limits" => limits}, socket) do
    limits = limit_fields(limits)
    errors = validate_limits(limits)

    if errors == [] do
      change(socket,
        limits: limits,
        limits_draft: limits,
        limits_errors: [],
        limits_message: "Run limits saved."
      )
    else
      change(socket, limits_draft: limits, limits_errors: errors, limits_message: nil)
    end
  end

  def event(_, _, socket), do: socket

  def finish(:scan, {:ok, {:ok, sources}}, socket) do
    change(socket, sources: sources, busy: nil, result: nil, message: "Source list updated.")
  end

  def finish(:scan, {:ok, {:error, message}}, socket),
    do: change(socket, busy: nil, scan_error: message)

  def finish(:scan, {:exit, _reason}, socket) do
    change(socket, busy: nil, scan_error: "The scan stopped. Scan again to retry.")
  end

  def finish(:test, {:ok, result}, socket), do: change(socket, busy: nil, result: result)

  def finish(:test, {:exit, _reason}, socket) do
    change(socket,
      busy: nil,
      result: %{status: :failed, message: "The test stopped. Test again to retry."}
    )
  end

  def finish(:save, {:ok, {:ok, saved}}, socket) do
    change(socket, busy: nil, saved: saved, message: "Source selection saved.")
  end

  def finish(:clear, {:ok, {:ok, nil}}, socket) do
    change(socket,
      busy: nil,
      saved: nil,
      draft: %{},
      result: nil,
      message: "Workspace default restored."
    )
  end

  def finish(_operation, {:ok, {:error, message}}, socket),
    do: change(socket, busy: nil, error: message)

  def finish(_operation, {:exit, _reason}, socket) do
    change(socket, busy: nil, error: "The change stopped. Try again.")
  end

  def summary(state) do
    effective = InferenceInventory.effective(state.sources, state.saved)

    [
      {"Source", effective.source_label},
      {"Model", InferenceInventory.model_name(state.sources, effective)},
      {"Reasoning effort", effective.reasoning_effort || "Source default"},
      {"Maximum concurrent runs", state.limits["concurrent"]},
      {"Queue", String.capitalize(state.limits["queue"])}
    ]
  end

  attr :state, :map, required: true
  attr :title, :string, default: nil

  def choice(assigns) do
    state = assigns.state

    assigns =
      assign(assigns,
        form: to_form(state.draft, as: :inference, id: "northline-inference-choice"),
        effective: InferenceInventory.effective(state.sources, state.saved)
      )

    ~H"""
    <UI.Inference.selector
      id="northline-inference"
      title={@title}
      form={@form}
      sources={@state.sources}
      saved={@state.saved}
      effective={@effective}
      busy={@state.busy}
      scan_error={@state.scan_error}
      error={@state.error}
      test_result={@state.result}
      search_sources
      on_scan="inference-scan"
      on_change="inference-change"
      on_submit="inference-submit"
      on_clear="inference-clear"
    >
      <:setup><UI.Navigation.link patch="/sources">Open source inventory</UI.Navigation.link></:setup>
    </UI.Inference.selector>
    <p :if={@state.message} class="northline-save-result" role="status">{@state.message}</p>
    """
  end

  attr :state, :map, required: true
  attr :title, :string, default: nil

  def pane(assigns) do
    state = assigns.state

    assigns =
      assign(assigns,
        limits:
          to_form(state.limits_draft, as: :limits, errors: state.limits_errors, action: :validate),
        queues: @queues
      )

    ~H"""
    <.choice state={@state} title={@title} />
    <UI.Layout.panel title="Run limits">
      <.form
        for={@limits}
        id="northline-run-limits"
        phx-change="limits-change"
        phx-submit="limits-save"
        class="admin-form"
        novalidate
      >
        <div class="northline-form-grid">
          <UI.Field.input
            field={@limits[:concurrent]}
            type="number"
            label="Maximum concurrent runs"
            min="1"
            max="10"
          />
          <UI.Field.input field={@limits[:queue]} type="select" label="Queue" options={@queues} />
        </div>
        <div class="northline-inline northline-form-actions">
          <UI.Button.button type="submit">Save run limits</UI.Button.button>
          <p :if={@state.limits_message} class="northline-save-result" role="status">
            {@state.limits_message}
          </p>
        </div>
      </.form>
    </UI.Layout.panel>
    <UI.Layout.panel title="Run configuration">
      <Settings.facts facts={summary(@state)} />
      <UI.Navigation.link patch="/runs" class="northline-panel-link">View runs</UI.Navigation.link>
    </UI.Layout.panel>
    <UI.Layout.panel title="Demo controls">
      <p class="muted">Choose a sample result to check recovery.</p>
      <form
        id="northline-inference-fixtures"
        phx-change="inference-scenario"
        class="northline-form-grid"
      >
        <UI.Field.input
          id="northline-scan-scenario"
          type="select"
          label="Sample scan result"
          name="scan"
          value={@state.scan_scenario}
          options={[{"Sources available", "available"}, {"Scan failure", "failure"}]}
          disabled={@state.busy != nil}
        />
        <UI.Field.input
          id="northline-write-scenario"
          type="select"
          label="Sample save and clear result"
          name="write"
          value={@state.write_scenario}
          options={[{"Success", "success"}, {"Failure", "failure"}]}
          disabled={@state.busy != nil}
        />
      </form>
    </UI.Layout.panel>
    """
  end

  defp write(socket, operation, selection, scenario) do
    socket
    |> change(busy: operation, error: nil, message: nil)
    |> start_async({:inference, operation}, fn ->
      sample(fn ->
        case scenario do
          "success" ->
            {:ok, selection}

          "failure" ->
            {:error, "The change failed. Select Success in Demo controls and try again."}
        end
      end)
    end)
  end

  defp change(socket, changes), do: update(socket, :inference, &Map.merge(&1, Map.new(changes)))

  defp sample(operation) do
    Process.sleep(450)
    operation.()
  end

  defp limit_fields(params), do: Map.take(params, ~w(concurrent queue))

  defp validate_limits(params) do
    checks = [
      concurrent: {valid_limit?(params["concurrent"]), "Enter a whole number from 1 to 10."},
      queue: {List.keymember?(@queues, params["queue"], 1), "Select a queue."}
    ]

    for {field, {false, message}} <- checks, do: {field, {message, []}}
  end

  defp valid_limit?(value) do
    case Integer.parse(value || "") do
      {limit, ""} -> limit in 1..10
      _ -> false
    end
  end
end
