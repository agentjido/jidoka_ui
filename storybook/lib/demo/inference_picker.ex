defmodule JidokaUIStorybook.Demo.InferencePicker do
  @moduledoc false
  use Phoenix.LiveComponent

  alias Jidoka.UI.{Field, Inference}
  alias JidokaUIStorybook.Demo.Inference, as: Demo

  @impl true
  def mount(socket) do
    {:ok,
     assign(socket,
       show_heading: true,
       sources: Demo.sources(),
       draft: Demo.draft(),
       draft_revision: 0,
       saved: Demo.saved(),
       scan_scenario: "available",
       write_scenario: "success",
       test_scenario: "prompt",
       pending_test: nil,
       busy: nil,
       scan_error: nil,
       error: nil,
       test_result: nil
     )}
  end

  @impl true
  def handle_event(
        "set-inference-scenario",
        %{"scan" => scan, "write" => write, "test" => test},
        %{assigns: %{busy: nil}} = socket
      )
      when scan in ["available", "empty", "failure", "removed-model", "removed-effort"] and
             write in ["success", "failure"] and test in ["prompt", "delayed"] do
    {:noreply, assign(socket, scan_scenario: scan, write_scenario: write, test_scenario: test)}
  end

  def handle_event("scan-sources", _params, %{assigns: %{busy: nil} = state} = socket) do
    scenario = state.scan_scenario

    {:noreply,
     socket
     |> assign(busy: :scan, scan_error: nil, error: nil, test_result: nil)
     |> start_async(:scan, fn -> sample(fn -> Demo.scan(scenario) end) end)}
  end

  def handle_event("change-inference-source", event, %{assigns: state} = socket)
      when state.busy in [nil, :test] do
    with {:ok, params} <- Map.fetch(event, state.form_name) do
      {:noreply, replace_draft(socket, reset_dependent_fields(params, state.draft))}
    else
      :error -> {:noreply, socket}
    end
  end

  def handle_event("submit-inference", event, %{assigns: %{busy: nil} = state} = socket) do
    # In an app, check the current actor and settings scope here and in the write.
    with intent when intent in ["save", "test"] <- Map.get(event, "intent", "save"),
         {:ok, params} <- Map.fetch(event, state.form_name),
         {:ok, selection} <- Inference.selection(state.sources, params) do
      {:noreply, submit(replace_draft(socket, params), intent, selection)}
    else
      _ -> {:noreply, assign(socket, error: "Check the selection and try again.")}
    end
  end

  def handle_event("clear-inference", _params, %{assigns: %{busy: nil} = state} = socket) do
    scenario = state.write_scenario

    {:noreply,
     socket
     |> assign(busy: :clear, error: nil)
     |> start_async(:write, fn -> sample(fn -> Demo.clear(scenario) end) end)}
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def handle_async(:scan, {:ok, {:ok, sources}}, socket),
    do: {:noreply, assign(socket, sources: sources, busy: nil)}

  def handle_async(:scan, {:ok, {:error, message}}, socket),
    do: {:noreply, assign(socket, scan_error: message, busy: nil)}

  def handle_async(:scan, {:exit, _reason}, socket) do
    {:noreply,
     assign(socket, scan_error: "The source scan failed. Scan again to retry.", busy: nil)}
  end

  def handle_async({:test, request}, outcome, %{assigns: state} = socket) do
    # A revision change invalidates the result even if the user returns to the same values.
    case state.pending_test do
      {^request, revision, selection} ->
        current? =
          state.draft_revision == revision &&
            Inference.selection(state.sources, state.draft) == {:ok, selection}

        result = if current?, do: test_result(outcome)
        {:noreply, assign(socket, pending_test: nil, busy: nil, test_result: result)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_async(:write, {:ok, {:ok, nil}}, socket) do
    {:noreply,
     socket
     |> replace_draft(%{})
     |> assign(saved: nil, busy: nil, test_result: nil)}
  end

  def handle_async(:write, {:ok, {:ok, saved}}, socket),
    do: {:noreply, assign(socket, saved: saved, busy: nil)}

  def handle_async(:write, {:ok, {:error, message}}, socket),
    do: {:noreply, assign(socket, error: message, busy: nil)}

  def handle_async(:write, {:exit, _reason}, socket) do
    {:noreply,
     assign(socket, error: "The change failed. Your saved source is unchanged.", busy: nil)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="jidoka-stack">
      <Inference.selector
        id={@id}
        title={@title}
        show_heading={@show_heading}
        aria-label={@title}
        form={to_form(@draft, as: @form_name, id: @id)}
        sources={@sources}
        saved={@saved}
        effective={Demo.effective(@sources, @saved)}
        busy={@busy}
        scan_error={@scan_error}
        error={@error}
        test_result={@test_result}
        search_sources
        summarize_match
        editable_while_testing
        target={@myself}
        on_scan="scan-sources"
        on_change="change-inference-source"
        on_submit="submit-inference"
        on_clear="clear-inference"
      >
        <:setup>
          <p>
            For an agent CLI, install the CLI and its ACP adapter. Sign in with the CLI, then scan again.
          </p>
        </:setup>
      </Inference.selector>
      <form
        id={@id <> "-scenario"}
        class="inference-preview__scenario"
        phx-change="set-inference-scenario"
        phx-target={@myself}
      >
        <Field.input
          id={@id <> "-scan-scenario"}
          type="select"
          label="Mock scan result"
          name="scan"
          value={@scan_scenario}
          options={[
            {"Sources available", "available"},
            {"No sources", "empty"},
            {"Scan failure", "failure"},
            {"Saved local model removed", "removed-model"},
            {"Only low reasoning effort available", "removed-effort"}
          ]}
          disabled={@busy != nil}
        />
        <Field.input
          id={@id <> "-write-scenario"}
          type="select"
          label="Mock save and clear result"
          name="write"
          value={@write_scenario}
          options={[{"Success", "success"}, {"Failure", "failure"}]}
          disabled={@busy != nil}
        />
        <Field.input
          id={@id <> "-test-scenario"}
          type="select"
          label="Mock test timing"
          name="test"
          value={@test_scenario}
          options={[{"Prompt response", "prompt"}, {"Delayed response", "delayed"}]}
          disabled={@busy != nil}
        />
      </form>
    </div>
    """
  end

  defp reset_dependent_fields(params, previous) do
    cond do
      params["source_id"] != previous["source_id"] ->
        Map.take(params, ["source_id"])

      (params["model_id"] || "") != (previous["model_id"] || "") ->
        Map.drop(params, ["custom_model_id", "reasoning_effort"])

      params["custom_model_id"] != previous["custom_model_id"] ->
        Map.delete(params, "reasoning_effort")

      true ->
        params
    end
  end

  defp replace_draft(%{assigns: %{draft: draft}} = socket, draft), do: socket

  defp replace_draft(socket, params) do
    socket
    |> assign(draft: params, test_result: nil, error: nil)
    |> update(:draft_revision, &(&1 + 1))
  end

  defp submit(socket, "save", selection) do
    %{sources: sources, write_scenario: scenario} = socket.assigns

    socket
    |> assign(busy: :save, error: nil)
    |> start_async(:write, fn -> sample(fn -> Demo.save(scenario, sources, selection) end) end)
  end

  defp submit(socket, "test", selection) do
    request = make_ref()
    %{draft_revision: revision, test_scenario: timing} = socket.assigns

    socket
    |> assign(
      busy: :test,
      pending_test: {request, revision, selection},
      test_result: nil,
      error: nil
    )
    |> start_async({:test, request}, fn ->
      if timing == "delayed", do: Process.sleep(2_000)
      sample(fn -> Demo.test_result(selection) end)
    end)
  end

  defp test_result({:ok, result}), do: result

  defp test_result({:exit, _reason}),
    do: %{status: :failed, message: "The test stopped. Try again."}

  defp sample(fun) do
    Process.sleep(450)
    fun.()
  end
end
