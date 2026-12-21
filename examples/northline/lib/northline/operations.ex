defmodule Northline.Operations do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.{ArtifactLibrary, InferenceInventory, InferenceSettings, Settings}

  @run_statuses [
    {:queued, "Queued", "neutral"},
    {:running, "Running", "info"},
    {:completed, "Completed", "success"},
    {:failed, "Failed", "danger"}
  ]
  @filter_defaults %{"query" => "", "status" => "all"}

  def filter_defaults, do: @filter_defaults

  def filter(params) do
    allowed = ["all" | Enum.map(@run_statuses, fn {key, _, _} -> to_string(key) end)]
    status = if params["status"] in allowed, do: params["status"], else: "all"

    %{"query" => String.slice(params["query"] || "", 0, 120), "status" => status}
  end

  def runs(assigns) do
    %{runs: runs, filters: filters} = assigns
    query = filters["query"] |> String.trim() |> String.downcase()

    rows =
      Enum.filter(runs, fn run ->
        {source, model, model_id, _effort} = run.snapshot

        filters["status"] in ["all", to_string(run.status)] &&
          Enum.any?(
            [run.id, run.name, run.area, run.description, source, model, model_id],
            fn text ->
              text |> String.downcase() |> String.contains?(query)
            end
          )
      end)

    assigns =
      assign(assigns,
        rows: rows,
        counts: Enum.frequencies_by(runs, & &1.status),
        statuses: @run_statuses,
        status_options: [
          {"All statuses", "all"}
          | Enum.map(@run_statuses, fn {key, name, _} -> {name, to_string(key)} end)
        ],
        filtered?: filters != @filter_defaults
      )

    ~H"""
    <div class="northline-advanced">
      <UI.Layout.page_header
        title="Runs"
        description="Track the agents that review stock, orders, and support tickets."
      >
        <:actions>
          <UI.Navigation.link patch="/settings/inference" variant="secondary">Configure inference</UI.Navigation.link>
        </:actions>
      </UI.Layout.page_header>
      <UI.Data.metric_group label="Runs by status" class="summary-grid northline-run-counts">
        <UI.Data.metric
          :for={{key, name, _tone} <- @statuses}
          label={name}
          value={Map.get(@counts, key, 0)}
        />
      </UI.Data.metric_group>
      <UI.Layout.panel title="Run history">
        <.form
          for={@filters}
          as={:run_filter}
          id="run-filters"
          phx-change="run-filter"
          phx-submit="run-filter"
          class="northline-run-filters"
        >
          <UI.Field.input
            id="run-query"
            name="run_filter[query]"
            type="search"
            label="Search runs"
            placeholder="Name, ID, or model"
            value={@filters["query"]}
            maxlength="120"
            phx-debounce="250"
          />
          <UI.Field.input
            id="run-status"
            name="run_filter[status]"
            type="select"
            label="Status"
            value={@filters["status"]}
            options={@status_options}
          />
          <UI.Button.button :if={@filtered?} variant="quiet" phx-click="reset-run-filter">Clear filters</UI.Button.button>
        </.form>
        <p class="northline-table-note northline-record-count" role="status">
          Showing {length(@rows)} of {length(@runs)} runs
        </p>
        <p :if={@rows == []} class="muted">No runs match these filters.</p>
        <UI.Table.table
          :if={@rows != []}
          label="Run history"
          class="northline-run-table"
          surface="inline"
        >
          <thead>
            <tr>
              <th scope="col">Run</th><th scope="col">Status</th><th scope="col">Model</th><th scope="col">
                Queued (CT)
              </th>
            </tr>
          </thead>
          <tbody>
            <tr :for={run <- @rows}>
              <th scope="row">
                <UI.Navigation.link patch={"/runs/" <> run.id}>{run.name}</UI.Navigation.link>
                <small class="northline-table-note">{run.id} · {run.area}</small>
              </th>
              <td><.run_status status={run.status} /></td>
              <td>{elem(run.snapshot, 1)}</td>
              <td class="northline-table-time">{run.queued_at}</td>
            </tr>
          </tbody>
        </UI.Table.table>
      </UI.Layout.panel>
      <UI.Layout.panel title="Current run configuration">
        <Settings.facts facts={InferenceSettings.summary(@inference)} />
      </UI.Layout.panel>
    </div>
    """
  end

  def run_detail(%{run: nil} = assigns),
    do: unavailable(assign(assigns, title: "Run unavailable", path: "/runs", list: "Runs"))

  def run_detail(assigns) do
    %{run: run} = assigns
    {source, model, model_id, effort} = run.snapshot

    assigns =
      assign(assigns,
        timing: [
          {"Queued (CT)", run.queued_at},
          {"Started (CT)", run.started_at || "Waiting to start"},
          {"Finished (CT)", run.finished_at || "Pending"},
          {"Duration", run.duration || "Pending"}
        ],
        model: [
          {"Source", source},
          {"Model", model},
          {"Model ID", model_id},
          {"Reasoning effort", effort}
        ]
      )

    ~H"""
    <div class="northline-advanced">
      <div><UI.Navigation.link patch="/runs">Back to Runs</UI.Navigation.link></div>
      <UI.Layout.page_header title={@run.name} description={@run.description}>
        <:meta>
          <.run_status status={@run.status} /><span class="muted">{@run.id} · {@run.area} · Nov 27, 2026</span>
        </:meta>
      </UI.Layout.page_header>
      <div class="northline-detail-grid">
        <UI.Layout.panel title="Effective model"><Settings.facts facts={@model} /></UI.Layout.panel>
        <UI.Layout.panel title="Timing"><Settings.facts facts={@timing} /></UI.Layout.panel>
      </div>
      <UI.Layout.panel title="Stages">
        <p :if={@run.stages == []} class="muted">Stages will appear when the run starts.</p>
        <ol :if={@run.stages != []} class="northline-detail-list">
          <li :for={{name, status, detail} <- @run.stages}>
            <div>
              <strong>{name}</strong><p class="northline-table-note">{detail}</p>
            </div>
            <.run_status status={status} />
          </li>
        </ol>
      </UI.Layout.panel>
      <UI.Layout.panel title="Logs">
        <p :if={@run.logs == []} class="muted">No log entries are available.</p>
        <ul :if={@run.logs != []} class="northline-run-logs">
          <li :for={{time, level, message} <- @run.logs}>
            <span>{time} CT</span><strong>{level}</strong><span>{message}</span>
          </li>
        </ul>
      </UI.Layout.panel>
      <UI.Layout.panel title="Artifacts">
        <p :if={@run.artifacts == []} class="muted">This run has no artifacts.</p>
        <UI.Navigation.disclosure :for={{filename, title, _} = artifact <- @run.artifacts}>
          <:summary>{filename}</:summary>
          <p>{title}</p>
          <ArtifactLibrary.preview
            artifact={artifact}
            library_path={ArtifactLibrary.path(@run.id, filename)}
          />
        </UI.Navigation.disclosure>
      </UI.Layout.panel>
    </div>
    """
  end

  def sources(assigns) do
    ~H"""
    <div class="northline-advanced">
      <UI.Layout.page_header
        title="Sources"
        description="Check which hosted APIs, local servers, and agent CLIs can run inference."
      >
        <:actions>
          <UI.Navigation.link patch="/settings/inference" variant="secondary">Change inference default</UI.Navigation.link>
        </:actions>
      </UI.Layout.page_header>
      <UI.Layout.panel title="Source inventory">
        <p class="northline-table-note northline-record-count">{length(@sources)} sample sources</p>
        <UI.Table.table label="Inference sources" class="northline-source-table" surface="inline">
          <thead>
            <tr>
              <th scope="col">Source</th><th scope="col">Type</th><th scope="col">Availability</th>
              <th scope="col">Available models</th><th scope="col">Last check</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={source <- @sources}>
              <th scope="row">
                <UI.Navigation.link patch={source_path(source)}>{source.label}</UI.Navigation.link>
              </th>
              <td>{InferenceInventory.kind(source.kind)}</td>
              <td><.availability status={source.status} /></td>
              <td>{source_models(source)}</td>
              <td class="northline-table-time">{source.checked_at}</td>
            </tr>
          </tbody>
        </UI.Table.table>
      </UI.Layout.panel>
    </div>
    """
  end

  def source_detail(%{source: nil} = assigns),
    do:
      unavailable(assign(assigns, title: "Source unavailable", path: "/sources", list: "Sources"))

  def source_detail(assigns) do
    source = assigns.source

    assigns =
      assign(assigns,
        facts: [
          {"Type", InferenceInventory.kind(source.kind)},
          {"Source ID", source.id},
          {"Last check", source.checked_at},
          {"Source default", source[:default_model] || "None"}
        ]
      )

    ~H"""
    <div class="northline-advanced">
      <div><UI.Navigation.link patch="/sources">Back to Sources</UI.Navigation.link></div>
      <UI.Layout.page_header title={@source.label} description={@source.detail}>
        <:meta><.availability status={@source.status} /></:meta>
        <:actions>
          <UI.Navigation.link patch="/settings/inference" variant="secondary">Change inference default</UI.Navigation.link>
        </:actions>
      </UI.Layout.page_header>
      <UI.Layout.panel title="Source details"><Settings.facts facts={@facts} /></UI.Layout.panel>
      <UI.Layout.panel title="Available models">
        <p :if={@source.models == []} class="muted">{source_models(@source)}</p>
        <ul :if={@source.models != []} class="northline-detail-list">
          <li :for={model <- @source.models}>
            <div>
              <strong>{model.label}</strong><p class="northline-table-note">{model.id}</p>
            </div>
            <span :if={model[:efforts]}>Reasoning effort: {Enum.map_join(
              model.efforts,
              ", ",
              &elem(&1, 0)
            )}</span>
          </li>
        </ul>
      </UI.Layout.panel>
    </div>
    """
  end

  defp unavailable(assigns) do
    ~H"""
    <div class="northline-advanced">
      <UI.Layout.page_header title={@title} description="This record is unavailable in the demo.">
        <:actions>
          <UI.Navigation.link patch={@path} variant="secondary">Back to {@list}</UI.Navigation.link>
        </:actions>
      </UI.Layout.page_header>
    </div>
    """
  end

  defp run_status(assigns) do
    {_key, name, tone} = List.keyfind(@run_statuses, assigns.status, 0)
    assigns = assign(assigns, name: name, tone: tone)

    ~H"""
    <UI.Badge.badge tone={@tone}>{@name}</UI.Badge.badge>
    """
  end

  defp availability(assigns) do
    {name, tone} = InferenceInventory.availability(assigns.status)
    assigns = assign(assigns, name: name, tone: tone)

    ~H"""
    <UI.Badge.badge tone={@tone}>{@name}</UI.Badge.badge>
    """
  end

  defp source_path(source), do: "/sources/" <> URI.encode(source.id, &URI.char_unreserved?/1)

  defp source_models(%{models: [_ | _] = models}), do: Enum.map_join(models, ", ", & &1.label)
  defp source_models(%{allow_default_model?: true}), do: "Source default"
  defp source_models(_source), do: "No models available"
end
