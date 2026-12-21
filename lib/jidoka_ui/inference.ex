defmodule Jidoka.UI.Inference do
  @moduledoc """
  Selects one inference source for a Phoenix application. The host supplies
  discovery results and handles scanning, testing, and saving.

  Pass a Phoenix form with the fields `source_id`, `model_id`,
  `custom_model_id`, and `reasoning_effort`. Initialize its parameters with
  `form_params/2` when a saved selection exists. The submit event contains the
  form parameters under its name and a top-level `"intent"` of `"save"` or
  `"test"`. Validate the submission with `selection/2` against the current
  inventory before applying either action.

  Each source has string `:id` and `:label` fields, a `:kind` of `:api`,
  `:local`, or `:harness`, and a `:status` of `:ready`, `:unverified`, or
  `:unavailable`. Add optional `:detail` text, `:models` with string IDs
  and labels, and `:allow_default_model?` or `:allow_custom_model?` when
  supported. Set `:efforts` to a list of label and value pairs on a source.
  A model may provide its own list, including an empty list.

  Supply `:busy` while an operation is in progress. A `:test_result` has a
  `:status` of `:passed` or `:failed` and a user-facing `:message`. It may
  also contain `:model_id` and `:duration_ms`. Clear the result when the
  draft or inventory changes. Match asynchronous results to the request and
  validated draft before you display them.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Button, Feedback, Field, Layout, Navigation}
  alias Phoenix.LiveView.JS

  @source_groups [api: "Hosted APIs", local: "Local model servers", harness: "Agent CLIs"]
  @custom_model "__custom__"

  @doc """
  Shows discovery, a draft selection, test feedback, and the saved selection.

  Supply a Phoenix form, sources that the user can access, saved state, and
  handlers for Scan, Change, Test, Save, and Clear. The form sends Test and
  Save through the submit handler. The `intent` value identifies the action.
  Give each selector a unique ID and each form a unique name and ID.

  Pass `effective` to show the selection the host uses now. It accepts the
  same selection fields as `saved`, plus an optional `source_label` for
  display. The host resolves the effective choice and checks access.
  Store `model_mode: :listed` on a saved catalog choice if its source also
  accepts custom IDs. This lets the selector identify a removed catalog entry.
  """
  attr(:id, :string, required: true)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:sources, :list, required: true)
  attr(:title, :string, default: "Inference")
  attr(:description, :string, default: "Choose a source for model requests or agent runs.")
  attr(:show_heading, :boolean, default: true, doc: "Show the heading inside the selector.")
  attr(:inventory_loaded, :boolean, default: true, doc: "The first scan returned an inventory.")
  attr(:save_disabled, :boolean, default: false, doc: "The host cannot accept a save.")
  attr(:test_disabled, :boolean, default: false, doc: "The host does not permit a test.")
  attr(:on_scan, :any, required: true, doc: "Scan event with no values. Pass nil to hide Scan.")
  attr(:on_change, :any, required: true, doc: "Form change event. It sends the form params.")
  attr(:on_submit, :any, required: true, doc: "Form submit event. It sends the form params.")
  attr(:on_clear, :any, default: nil, doc: "Event sent by Clear selection. It has no values.")
  attr(:target, :any, default: nil)
  attr(:busy, :atom, values: [nil, :scan, :test, :save, :clear], default: nil)

  attr(:editable_while_testing, :boolean,
    default: false,
    doc: "Keep fields editable during a test. The host must discard results for older drafts."
  )

  attr(:search_sources, :boolean, default: false, doc: "Use a searchable source field.")
  attr(:scan_error, :string, default: nil)
  attr(:error, :string, default: nil)
  attr(:saved, :map, default: nil)
  attr(:effective, :map, default: nil)

  attr(:summarize_match, :boolean,
    default: false,
    doc: "Combine matching saved and effective settings."
  )

  attr(:test_result, :map, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:setup, doc: "Host instructions or links for credentials, local servers, and CLI setup.")

  @spec selector(map()) :: Phoenix.LiveView.Rendered.t()
  def selector(assigns) do
    %{form: draft_form, sources: sources} = assigns

    params =
      Map.new(
        ~w(source_id model_id custom_model_id reasoning_effort)a,
        &{to_string(&1), draft_form[&1].value}
      )

    {available, unavailable} = Enum.split_with(sources, &selectable?/1)
    source = find_source(available, params["source_id"])
    saved_source = assigns.saved && find_source(sources, assigns.saved.source_id)
    saved_warning = if assigns.inventory_loaded, do: saved_warning(sources, assigns.saved)
    effective_source = assigns.effective && find_source(sources, assigns.effective[:source_id])

    model_id =
      if params["model_id"] == @custom_model,
        do: params["custom_model_id"],
        else: params["model_id"]

    selection = selection(sources, params)

    assigns =
      assign(assigns,
        source: source,
        options: source_options(available),
        search_options:
          if(assigns.search_sources, do: searchable_source_options(sources), else: []),
        available_count: length(available),
        unavailable: unavailable,
        models: models(source),
        custom_model: @custom_model,
        efforts: efforts(source, model_entry(source, present(model_id))),
        saved_source: saved_source,
        saved_warning: saved_warning,
        effective_source: effective_source,
        combined:
          assigns.summarize_match and is_nil(saved_warning) and
            same_choice?(assigns.saved, assigns.effective),
        valid?: match?({:ok, _}, selection),
        dirty?: saved_warning != nil || !saved?(selection, assigns.saved),
        selection_message: selection_message(selection)
      )

    ~H"""
    <section id={@id} class={["jidoka-inference jidoka-stack", @class]} {@rest}>
      <Layout.page_header :if={@show_heading && @title} title={@title} description={@description} />

      <Layout.panel aria-labelledby={@id <> "-source-heading"}>
        <header class="jidoka-inference__header">
          <div>
            <h2 id={@id <> "-source-heading"}>Model source</h2>
            <p id={@id <> "-scan-status"} role="status">
              {scan_status(@busy, @available_count, @scan_error, @inventory_loaded)}
            </p>
          </div>
          <Button.button
            :if={@on_scan}
            id={@id <> "-scan"}
            variant="secondary"
            phx-click={is_nil(@busy) && @on_scan}
            phx-target={@target}
            aria-disabled={@busy == :scan && "true"}
            aria-describedby={@id <> "-scan-status"}
            disabled={@busy not in [nil, :scan]}
          >
            {if @busy == :scan, do: "Scanning…", else: "Scan sources"}
          </Button.button>
        </header>

        <Feedback.alert :if={@scan_error} id={@id <> "-scan-error"} tone="warning" urgency="polite">
          {@scan_error}
        </Feedback.alert>
        <Feedback.alert :if={@error} id={@id <> "-selection-error"} tone="danger" urgency="assertive">
          {@error}
        </Feedback.alert>

        <.form
          :let={form}
          :if={@available_count > 0}
          id={@id <> "-form"}
          for={@form}
          method="post"
          phx-change={@on_change}
          phx-submit={@on_submit}
          phx-target={@target}
        >
          <fieldset
            class="jidoka-inference__fields"
            disabled={@busy != nil && !(@busy == :test && @editable_while_testing)}
          >
            <div class="jidoka-inference__grid">
              <Jidoka.UI.Controls.combobox
                :if={@search_sources}
                id={form[:source_id].id <> "-search"}
                name={form[:source_id].name}
                label="Source"
                value={form[:source_id].value}
                placeholder="Search sources"
              >
                <:option
                  :for={{group, option_source} <- @search_options}
                  value={option_source.id}
                  group={group}
                  disabled={!selectable?(option_source)}
                >
                  {option_source.label}
                </:option>
              </Jidoka.UI.Controls.combobox>
              <Field.input
                :if={!@search_sources}
                field={form[:source_id]}
                type="select"
                label="Source"
                prompt="Choose a source"
                options={@options}
              />
              <Field.input
                :if={@models != []}
                field={form[:model_id]}
                type="select"
                label="Model"
                prompt={model_prompt(@source)}
                options={model_options(@source, @models)}
              />
              <Field.input
                :if={@source && @models == [] && @source[:allow_custom_model?]}
                field={form[:model_id]}
                label="Model ID"
                description={
                  if @source[:allow_default_model?], do: "Leave blank to use the source default."
                }
                autocomplete="off"
                spellcheck="false"
              />
              <Field.input
                :if={
                  @models != [] && @source[:allow_custom_model?] &&
                    form[:model_id].value == @custom_model
                }
                field={form[:custom_model_id]}
                label="Custom model ID"
                autocomplete="off"
                spellcheck="false"
              />
              <div
                :if={
                  @source && @models == [] && !@source[:allow_custom_model?] &&
                    @source[:allow_default_model?]
                }
                class="jidoka-inference__default"
              >
                <strong>Model</strong>
                <p>Source default</p>
              </div>
              <Field.input
                :if={@efforts != []}
                field={form[:reasoning_effort]}
                type="select"
                label="Reasoning effort"
                prompt="Source default"
                options={@efforts}
              />
            </div>

            <div :if={@source} class="jidoka-inference__source" aria-live="polite">
              <div>
                <strong>{@source[:engine_label] || source_engine(@source.kind)}</strong>
                <p :if={@source[:detail]}>{@source.detail}</p>
              </div>
              <.readiness status={@source.status} />
            </div>

            <div class="jidoka-actions">
              <Button.button
                id={@id <> "-save"}
                type="submit"
                name="intent"
                value="save"
                disabled={@save_disabled || !@valid? || !@dirty? || @busy != nil}
                loading={@busy == :save}
              >
                {if @busy == :save, do: "Saving…", else: "Save source"}
              </Button.button>
              <Button.button
                id={@id <> "-test"}
                type="submit"
                name="intent"
                value="test"
                variant="secondary"
                disabled={@test_disabled || !@valid? || @busy != nil}
                loading={@busy == :test}
              >
                {if @busy == :test, do: "Testing…", else: "Test source"}
              </Button.button>
            </div>
            <p class="jidoka-inference__hint" role="status">
              {@selection_message ||
                "Test source sends a short request. Save source applies your selection."}
              <span :if={@valid? && @source[:test_notice]}>{@source.test_notice}</span>
            </p>
          </fieldset>
        </.form>

        <p
          :if={@inventory_loaded && @available_count == 0 && @busy != :scan && !@scan_error}
          class="jidoka-inference__empty"
        >
          No sources are available. Set up a source, then scan again.
        </p>

        <.probe_feedback :if={@test_result} id={@id <> "-test-result"} result={@test_result} />

        <div :if={@saved} id={@combined && @id <> "-effective"} class="jidoka-inference__saved">
          <div>
            <strong>{if @combined, do: "Saved and effective source", else: "Saved source"}</strong>
            <p>
              {(@saved_source && @saved_source.label) || @saved[:source_label] || @saved.source_id}
              <span aria-hidden="true">·</span>
              {@saved[:model_id] || "Source default"}
              <span :if={@saved[:reasoning_effort]}> · {humanize(@saved.reasoning_effort)} reasoning</span>
            </p>
            <p :if={@saved_warning} class="jidoka-inference__warning">{@saved_warning}</p>
          </div>
          <Button.button
            :if={@on_clear}
            id={@id <> "-clear"}
            variant="quiet"
            phx-click={@on_clear}
            phx-target={@target}
            disabled={@busy != nil}
            loading={@busy == :clear}
          >
            {if @busy == :clear, do: "Clearing…", else: "Clear selection"}
          </Button.button>
        </div>

        <div :if={@effective && !@combined} id={@id <> "-effective"} class="jidoka-inference__saved">
          <div>
            <strong>Effective source</strong>
            <p>
              {@effective[:source_label] || (@effective_source && @effective_source.label) ||
                @effective[:source_id]}
              <span aria-hidden="true">·</span>
              {@effective[:model_id] || "Source default"}
              <span :if={@effective[:reasoning_effort]}>
                · {humanize(@effective.reasoning_effort)} reasoning
              </span>
            </p>
          </div>
        </div>
      </Layout.panel>

      <Navigation.disclosure
        :if={@unavailable != [] || @setup != []}
        id={@id <> "-setup"}
        class="jidoka-inference__setup"
        phx-mounted={JS.ignore_attributes("open")}
      >
        <:summary>
          Source setup and troubleshooting
          <span :if={@unavailable != []} class="jidoka-inference__setup-count">
            {length(@unavailable)} unavailable
          </span>
        </:summary>
        <ul :if={@unavailable != []} class="jidoka-inference__unavailable">
          <li :for={source <- @unavailable}>
            <strong>{source.label}</strong>
            <p>{source[:detail] || "Check the setup for this source."}</p>
          </li>
        </ul>
        {render_slot(@setup)}
      </Navigation.disclosure>
    </section>
    """
  end

  @type selection :: %{
          source_id: String.t(),
          model_id: String.t() | nil,
          reasoning_effort: String.t() | nil
        }

  @doc "Checks posted form parameters against the available sources and returns the draft selection."
  @spec selection([map()], map()) ::
          {:ok, selection()} | {:error, :source_id | :model_id | :reasoning_effort}
  def selection(sources, params) do
    with %{id: id} = source <- find_source(sources, params["source_id"]),
         true <- selectable?(source),
         {:ok, model_id, model} <- selected_model(source, params),
         effort = present(params["reasoning_effort"]),
         true <-
           is_nil(effort) || Enum.any?(efforts(source, model), &(elem(&1, 1) == effort)) ||
             {:error, :reasoning_effort} do
      {:ok, %{source_id: id, model_id: model_id, reasoning_effort: effort}}
    else
      {:error, field} -> {:error, field}
      _unavailable -> {:error, :source_id}
    end
  end

  @doc "Converts a saved selection into parameters for the selector form."
  @spec form_params([map()], map() | nil) :: %{optional(String.t()) => String.t() | nil}
  def form_params(_sources, nil), do: %{}

  def form_params(sources, %{source_id: id} = saved) do
    source = find_source(sources, id)
    model_id = saved[:model_id]

    params = %{
      "source_id" => id,
      "model_id" => model_id,
      "reasoning_effort" => saved[:reasoning_effort]
    }

    if source && saved[:model_mode] != :listed && source[:allow_custom_model?] &&
         models(source) != [] && is_binary(model_id) &&
         is_nil(model_entry(source, model_id)) do
      Map.merge(params, %{"model_id" => @custom_model, "custom_model_id" => model_id})
    else
      params
    end
  end

  attr(:status, :atom, required: true)

  defp readiness(assigns) do
    ~H"""
    <Feedback.status_indicator
      state={if @status == :ready, do: "ready", else: "unknown"}
      label={if @status == :ready, do: "Available", else: "Needs a test"}
    />
    """
  end

  attr(:id, :string, required: true)
  attr(:result, :map, required: true)

  defp probe_feedback(assigns) do
    ~H"""
    <Feedback.alert
      id={@id}
      title={if @result.status == :passed, do: "Test passed", else: "Test failed"}
      tone={if @result.status == :passed, do: "success", else: "danger"}
      urgency="polite"
    >
      <div class="jidoka-inference__result">
        <p>{@result.message}</p>
        <p :if={@result[:model_id] || @result[:duration_ms]} class="jidoka-inference__hint">
          {Enum.join(
            Enum.reject([@result[:model_id], duration(@result[:duration_ms])], &is_nil/1),
            " · "
          )}
        </p>
      </div>
    </Feedback.alert>
    """
  end

  defp scan_status(:scan, _count, _error, _loaded), do: "Looking for sources…"
  defp scan_status(_busy, _count, error, _loaded) when is_binary(error), do: "Source scan failed"
  defp scan_status(_busy, _count, _error, false), do: "Sources have not been scanned."
  defp scan_status(_busy, 1, _error, true), do: "1 source available"
  defp scan_status(_busy, count, _error, true), do: "#{count} sources available"

  defp selection_message({:ok, _}), do: nil
  defp selection_message({:error, :source_id}), do: "Choose a source to save or test it."
  defp selection_message({:error, :model_id}), do: "Choose or enter a model to continue."

  defp selection_message({:error, :reasoning_effort}),
    do: "Choose a reasoning effort that the model supports."

  defp saved_warning(_sources, nil), do: nil

  defp saved_warning(sources, saved) do
    source = find_source(sources, saved.source_id)

    if selectable?(source) && saved[:model_mode] == :listed &&
         is_nil(model_entry(source, saved[:model_id])) do
      "This saved model is unavailable."
    else
      case selection(sources, form_params(sources, saved)) do
        {:ok, _} -> nil
        {:error, :source_id} -> "This saved source is unavailable."
        {:error, :model_id} -> "This saved model is unavailable."
        {:error, :reasoning_effort} -> "This saved reasoning effort is unavailable."
      end
    end
  end

  defp source_engine(:api), do: "ReqLLM · Hosted API"
  defp source_engine(:local), do: "ReqLLM · Local model server"
  defp source_engine(:harness), do: "Jido Harness · Agent CLI"

  defp source_options(sources) do
    for {kind, label} <- @source_groups,
        options = for(%{kind: ^kind} = source <- sources, do: {source.label, source.id}),
        options != [],
        do: {label, options}
  end

  defp searchable_source_options(sources) do
    for {kind, group} <- @source_groups, %{kind: ^kind} = source <- sources, do: {group, source}
  end

  defp model_options(source, models) do
    options = Enum.map(models, &{&1.label, &1.id})

    if source[:allow_custom_model?],
      do: options ++ [{"Enter a custom model ID", @custom_model}],
      else: options
  end

  defp model_prompt(source) do
    if source[:allow_default_model?], do: "Use source default", else: "Choose a model"
  end

  defp selected_model(source, params) do
    id = present(params["model_id"])
    model = model_entry(source, id)

    cond do
      model -> {:ok, id, model}
      is_nil(id) && source[:allow_default_model?] -> {:ok, nil, nil}
      source[:allow_custom_model?] -> custom_model(source, id, params)
      true -> {:error, :model_id}
    end
  end

  defp custom_model(source, id, params) do
    case {models(source), id} do
      {[], id} when is_binary(id) ->
        {:ok, id, nil}

      {[_ | _], @custom_model} ->
        case present(params["custom_model_id"]) do
          nil -> {:error, :model_id}
          id -> {:ok, id, model_entry(source, id)}
        end

      _other ->
        {:error, :model_id}
    end
  end

  defp selectable?(%{status: status}), do: status in [:ready, :unverified]
  defp selectable?(_), do: false

  defp same_choice?(%{source_id: id} = saved, %{source_id: id} = effective) when is_binary(id) do
    saved[:model_id] == effective[:model_id] and
      saved[:reasoning_effort] == effective[:reasoning_effort] and
      (is_nil(effective[:source_label]) or effective[:source_label] == saved[:source_label])
  end

  defp same_choice?(_, _), do: false

  defp saved?({:ok, selection}, %{source_id: id} = saved) do
    selection == %{
      source_id: id,
      model_id: saved[:model_id],
      reasoning_effort: saved[:reasoning_effort]
    }
  end

  defp saved?(_selection, _saved), do: false

  defp find_source(sources, id), do: Enum.find(sources, &(&1.id == id))
  defp model_entry(source, id), do: Enum.find(models(source), &(&1.id == id))

  defp models(source), do: (source && source[:models]) || []

  defp efforts(_source, %{efforts: efforts}), do: efforts
  defp efforts(source, _model), do: (source && source[:efforts]) || []

  defp duration(nil), do: nil
  defp duration(ms), do: "#{ms} ms"

  defp humanize(value), do: value |> String.replace(["_", "-"], " ") |> String.capitalize()

  defp present(value) when is_binary(value) do
    case String.trim(value) do
      "" -> nil
      value -> value
    end
  end

  defp present(_value), do: nil
end
