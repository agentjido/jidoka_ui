defmodule JidokaUIStorybook.SourceIngestionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  @max_bytes 65_536
  @source_types ~w(.txt .md .csv)
  @profile_types ~w(.png .jpg .jpeg)

  def doc,
    do: "Upload fixture files, retry a failed ingestion, and inspect the results as sources."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     socket
     |> assign(run: nil, sources: %{}, source: nil, drawer_open: false, profile: nil)
     |> allow_upload(:source_files,
       accept: @source_types,
       max_entries: 3,
       max_file_size: @max_bytes,
       auto_upload: true
     )
     |> allow_upload(:profile_photo,
       accept: @profile_types,
       max_entries: 1,
       max_file_size: @max_bytes,
       auto_upload: true
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("select-files", _, socket), do: {:noreply, socket}

  def handle_event("cancel-upload", %{"upload" => name, "ref" => ref}, socket)
      when name in ~w(source_files profile_photo) do
    key = String.to_existing_atom(name)

    if Enum.any?(socket.assigns.uploads[key].entries, &(&1.ref == ref)),
      do: {:noreply, cancel_upload(socket, key, ref)},
      else: {:noreply, socket}
  end

  def handle_event("save-profile", _, socket) do
    {ready, _pending} = uploaded_entries(socket, :profile_photo)

    case ready do
      [_entry] ->
        [name] =
          consume_uploaded_entries(socket, :profile_photo, fn _metadata, entry ->
            {:ok, entry.client_name}
          end)

        {:noreply, assign(socket, :profile, name)}

      [] ->
        {:noreply, socket}
    end
  end

  def handle_event("ingest", _, %{assigns: %{run: run}} = socket)
      when is_nil(run) or run.state in ["complete", "partial"] do
    case uploaded_entries(socket, :source_files) do
      {[_ | _], []} ->
        files = consume_uploaded_entries(socket, :source_files, &source_metadata/2)
        {:noreply, queue_run(socket, files, true)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event(
        "retry-ingestion",
        _,
        %{assigns: %{run: %{state: "partial", files: files}}} = socket
      ) do
    files =
      Enum.map(files, fn file ->
        if file.status == "failed", do: %{file | status: "queued"}, else: file
      end)

    {:noreply, queue_run(socket, files, false)}
  end

  def handle_event("select-source", %{"values" => [id]}, socket) do
    if Map.has_key?(socket.assigns.sources, id),
      do: {:noreply, assign(socket, :source, id)},
      else: {:noreply, socket}
  end

  def handle_event("source-drawer", %{"open" => value}, socket) when is_boolean(value),
    do: {:noreply, assign(socket, :drawer_open, value)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info(
        {:start_ingestion, ticket},
        %{assigns: %{run: %{ticket: ticket} = run}} = socket
      ) do
    Process.send_after(self(), {:next_source, ticket}, 650)
    {:noreply, assign(socket, :run, %{run | state: "processing"})}
  end

  def handle_info({:next_source, ticket}, %{assigns: %{run: %{ticket: ticket} = run}} = socket) do
    index = Enum.find_index(run.files, &(&1.status == "queued"))
    file = Enum.at(run.files, index)

    file = %{
      file
      | status:
          if(run.fail_csv && Path.extname(file.label) == ".csv", do: "failed", else: "complete")
    }

    files = List.replace_at(run.files, index, file)
    socket = if file.status == "complete", do: add_source(socket, file), else: socket

    state =
      cond do
        Enum.any?(files, &(&1.status == "queued")) ->
          Process.send_after(self(), {:next_source, ticket}, 650)
          "processing"

        Enum.any?(files, &(&1.status == "failed")) ->
          "partial"

        true ->
          "complete"
      end

    {:noreply, assign(socket, :run, %{run | state: state, files: files})}
  end

  def handle_info(_, socket), do: {:noreply, socket}

  defp source_metadata(%{path: path}, entry) do
    snippet =
      with {:ok, contents} <- File.read(path),
           true <- String.valid?(contents) do
        String.slice(contents, 0, 250)
      else
        _ -> "A text preview is unavailable."
      end

    {:ok,
     %{
       id: "source-#{System.unique_integer([:positive])}",
       label: entry.client_name,
       kind: entry.client_type,
       snippet: snippet,
       status: "queued"
     }}
  end

  defp queue_run(socket, files, fail_csv) do
    ticket = make_ref()
    Process.send_after(self(), {:start_ingestion, ticket}, 650)
    assign(socket, :run, %{ticket: ticket, state: "queued", files: files, fail_csv: fail_csv})
  end

  defp add_source(socket, file) do
    assign(socket,
      sources: Map.put(socket.assigns.sources, file.id, file),
      source: socket.assigns.source || file.id
    )
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    files = if assigns.run, do: assigns.run.files, else: []

    assigns =
      assign(assigns,
        running: assigns.run != nil && assigns.run.state in ["queued", "processing"],
        processed: Enum.count(files, &(&1.status in ["complete", "failed"])),
        failures: for(file <- files, file.status == "failed", do: file.label),
        total: length(files),
        nodes:
          for(
            {_id, source} <- Enum.sort_by(assigns.sources, fn {_id, file} -> file.label end),
            do: %{value: source.id, label: source.label}
          ),
        selected: assigns.sources[assigns.source]
      )

    ~H"""
    <section id="source-ingestion-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.page_header title="Upload and ingest sources" />
      <UI.Layout.panel title="Add source files">
        <form
          id="ingest-source-files"
          class="jidoka-stack"
          phx-change="select-files"
          phx-submit="ingest"
        >
          <UI.Upload.queue
            id="source-file-queue"
            upload={@uploads.source_files}
            label="Choose source files"
            description="Choose up to three .txt, .md, or .csv files. The limit is 64 KB per file."
            on_cancel="cancel-upload"
            disabled={@running}
          />
          <div class="jidoka-actions">
            <UI.Button.button
              type="submit"
              disabled={@running || !Enum.any?(@uploads.source_files.entries, & &1.valid?)}
            >Start ingestion</UI.Button.button>
          </div>
        </form>
      </UI.Layout.panel>

      <div id="source-health" role="status" aria-atomic="true">
        <UI.Feedback.alert
          :if={@run && @run.state in ["partial", "complete"]}
          id="source-health-banner"
          title="Source health"
          tone={if @run.state == "partial", do: "warning", else: "success"}
        >
          <p>
            {if @run.state == "partial",
              do: "The working sources are available. Retry the remaining files.",
              else: "All files in this run are available in Sources."}
          </p>
        </UI.Feedback.alert>
      </div>
      <UI.Upload.ingestion_run
        :if={@run}
        id="source-ingestion-run"
        state={@run.state}
        processed={@processed}
        total={@total}
        failed={@failures}
        on_retry="retry-ingestion"
        source_href={if @nodes != [], do: "#ingested-sources"}
      />
      <UI.Sources.browser
        id="ingested-sources"
        nodes={@nodes}
        source={@selected}
        title="Ingested sources"
        on_select="select-source"
        drawer_open={@drawer_open}
        on_drawer_change="source-drawer"
      >
        <UI.Content.code_block :if={@selected} text={@selected.snippet} />
      </UI.Sources.browser>

      <UI.Layout.panel title="Profile photo">
        <form
          id="upload-profile-photo"
          class="jidoka-stack"
          phx-change="select-files"
          phx-submit="save-profile"
        >
          <UI.Upload.queue
            id="profile-photo-queue"
            upload={@uploads.profile_photo}
            label="Choose profile photo"
            description="Choose a PNG or JPEG file up to 64 KB."
            drop?={false}
            on_cancel="cancel-upload"
          />
          <div class="jidoka-actions">
            <UI.Button.button
              type="submit"
              disabled={!Enum.any?(@uploads.profile_photo.entries, & &1.valid?)}
            >
              Save photo
            </UI.Button.button>
          </div>
          <p :if={@profile} role="status">Sample profile photo saved: {@profile}</p>
        </form>
      </UI.Layout.panel>
    </section>
    """
  end
end
