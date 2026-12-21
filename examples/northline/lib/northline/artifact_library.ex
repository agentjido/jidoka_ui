defmodule Northline.ArtifactLibrary do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias Northline.Settings

  def filter_defaults, do: %{"query" => "", "area" => ""}

  def filter(params, runs) do
    areas = runs |> files() |> Enum.map(& &1.run.area)
    area = if params["area"] in areas, do: params["area"], else: ""
    query = params["query"]
    %{"query" => if(is_binary(query), do: String.slice(query, 0, 120), else: ""), "area" => area}
  end

  def file(runs, run_id, filename) do
    runs |> files() |> Enum.find(&(&1.run.id == run_id && elem(&1.artifact, 0) == filename))
  end

  def path(run_id, filename),
    do: "/files/" <> run_id <> "/" <> URI.encode(filename, &URI.char_unreserved?/1)

  defp files(runs),
    do: for(run <- runs, artifact <- run.artifacts, do: %{run: run, artifact: artifact})

  attr :runs, :list, required: true
  attr :filters, :map, required: true

  def page(assigns) do
    files = files(assigns.runs)
    areas = files |> Enum.map(& &1.run.area) |> Enum.uniq() |> Enum.sort()
    query = assigns.filters["query"] |> String.trim() |> String.downcase()
    area = assigns.filters["area"]

    results =
      Enum.filter(files, fn %{run: run, artifact: {name, title, _}} ->
        (area == "" || run.area == area) &&
          Enum.any?(
            [name, title, run.name, run.id],
            &String.contains?(String.downcase(&1), query)
          )
      end)

    assigns =
      assign(assigns,
        files: results,
        filter: to_form(assigns.filters, as: :files),
        filtered?: assigns.filters != filter_defaults(),
        areas: [{"All areas", ""} | Enum.map(areas, &{&1, &1})],
        total: length(files)
      )

    ~H"""
    <UI.Layout.page_header
      title="Files and artifacts"
      description="Find reports and handoff notes from Northline agent runs."
    >
      <:actions>
        <UI.Navigation.link patch="/runs" variant="secondary">Open runs</UI.Navigation.link>
      </:actions>
    </UI.Layout.page_header>
    <UI.Layout.panel title="Run files">
      <.form
        for={@filter}
        id="artifact-filters"
        phx-change="artifact-filter"
        phx-submit="artifact-filter"
        class="northline-run-filters"
      >
        <UI.Field.input
          id="artifact-search"
          type="search"
          field={@filter[:query]}
          label="Search files"
          placeholder="Name, title, or run ID"
          maxlength="120"
          phx-debounce="250"
        />
        <UI.Field.input type="select" field={@filter[:area]} label="Area" options={@areas} />
        <UI.Button.button :if={@filtered?} variant="quiet" phx-click="reset-artifact-filter">Clear filters</UI.Button.button>
      </.form>
      <p class="northline-table-note northline-record-count" role="status">
        Showing {length(@files)} of {@total} files
      </p>
      <UI.Feedback.empty_state
        :if={@files == []}
        title="No files match these filters"
        description="Clear the search or select another area."
        variant="inline"
      />
      <UI.Table.table :if={@files != []} label="Run files" surface="inline">
        <thead>
          <tr>
            <th scope="col">File</th>
            <th scope="col">Area</th>
            <th scope="col">Run</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={%{run: run, artifact: {name, title, _}} <- @files}>
            <th scope="row">
              <UI.Navigation.link patch={path(run.id, name)}>{name}</UI.Navigation.link>
              <small class="northline-table-note">{title}</small>
            </th>
            <td>{run.area}</td>
            <td><UI.Navigation.link patch={"/runs/" <> run.id}>{run.id}</UI.Navigation.link></td>
          </tr>
        </tbody>
      </UI.Table.table>
    </UI.Layout.panel>
    """
  end

  attr :file, :map, required: true

  def detail(%{file: nil} = assigns) do
    ~H"""
    <UI.Layout.page_header title="File unavailable">
      <:back><UI.Navigation.link patch="/files" variant="quiet">All files</UI.Navigation.link></:back>
    </UI.Layout.page_header>
    <UI.Feedback.empty_state title="File unavailable" description="Choose a file from the library." />
    """
  end

  def detail(assigns) do
    {name, title, _} = assigns.file.artifact
    assigns = assign(assigns, name: name, title: title)

    ~H"""
    <UI.Layout.page_header title={@name} description={@title}>
      <:back><UI.Navigation.link patch="/files" variant="quiet">All files</UI.Navigation.link></:back>
    </UI.Layout.page_header>
    <UI.Layout.split rail_label="File source" class="record-workspace">
      <UI.Layout.panel title="Preview">
        <.preview artifact={@file.artifact} />
      </UI.Layout.panel>
      <:rail>
        <UI.Layout.panel title="Source run">
          <Settings.facts facts={[{"Area", @file.run.area}, {"Run ID", @file.run.id}]} />
          <UI.Navigation.link patch={"/runs/" <> @file.run.id}>{@file.run.name}</UI.Navigation.link>
        </UI.Layout.panel>
      </:rail>
    </UI.Layout.split>
    """
  end

  attr :artifact, :any, required: true
  attr :library_path, :string, default: nil

  def preview(assigns) do
    {name, _title, content} = assigns.artifact
    assigns = assign(assigns, name: name, content: content)

    ~H"""
    <pre class="northline-artifact">{@content}</pre>
    <UI.Layout.toolbar>
      <UI.Navigation.link
        href={"data:text/plain;base64," <> Base.encode64(@content)}
        download={@name}
      >Download {@name}</UI.Navigation.link>
      <UI.Navigation.link :if={@library_path} patch={@library_path}>Open in Files</UI.Navigation.link>
    </UI.Layout.toolbar>
    """
  end
end
