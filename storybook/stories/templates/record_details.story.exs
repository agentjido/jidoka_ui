defmodule JidokaUIStorybook.RecordDetailsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Dialog, Drawer}

  @records [
    %{
      id: "RUN-81",
      title: "Release check",
      kind: "Run report",
      description: "The runner completed the release checks and saved a summary.",
      status: "Ready",
      tone: "success",
      facts: [{"Repository", "review-tools"}, {"Revision", "r3"}],
      evidence: "check=passed\nrevision=r3"
    },
    %{
      id: "USR-13",
      title: "Sam Lee",
      kind: "Workspace user",
      description: "Sam reviews release records for the operations team.",
      status: "Active",
      tone: "info",
      initials: "SL",
      facts: [{"Team", "Release operations"}, {"Role", "Reviewer"}, {"Email", "sam@example.test"}]
    },
    %{
      id: "EVT-15",
      title: "Review handoff",
      kind: "Scheduled event",
      description: "Walk through outstanding decisions before the release window.",
      status: "Scheduled",
      tone: "neutral",
      time: ~U[2026-12-04 10:30:00Z],
      facts: [{"Owner", "Release operations"}, {"Location", "Review desk"}]
    }
  ]
  @order Enum.map(@records, & &1.id)
  @placements [{"Page", "page"}, {"Drawer", "drawer"}, {"Dialog", "dialog"}]
  @modes [
    {"Simple confirm", "simple"},
    {"Warning", "warning"},
    {"Items list", "list"},
    {"Acknowledgement", "checkbox"},
    {"Type a reference", "typed"}
  ]

  def doc, do: "Inspect records and preview an explicitly confirmed removal and undo."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       records: Map.new(@records, &{&1.id, &1}),
       selected: MapSet.new(),
       detail: nil,
       placement: "page",
       permitted: true,
       mode: "simple",
       request: nil,
       pending: nil,
       last_removed: [],
       feedback: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event(
        "detail-placement",
        %{"placement" => placement},
        %{assigns: %{request: nil}} = socket
      )
      when placement in ~w(page drawer dialog),
      do: {:noreply, assign(socket, placement: placement, detail: nil)}

  def handle_event("removal-mode", %{"mode" => mode}, %{assigns: %{request: nil}} = socket)
      when mode in ~w(simple warning list checkbox typed),
      do: {:noreply, assign(socket, :mode, mode)}

  def handle_event("removal-permission", %{"permitted" => value}, socket)
      when value in ~w(true false),
      do: {:noreply, assign(socket, :permitted, value == "true")}

  def handle_event("inspect-record", %{"id" => id}, socket) do
    if Map.has_key?(socket.assigns.records, id),
      do: {:noreply, assign(socket, :detail, id)},
      else: {:noreply, socket}
  end

  def handle_event("close-details", %{"open" => false}, %{assigns: %{request: nil}} = socket),
    do: {:noreply, assign(socket, :detail, nil)}

  def handle_event("close-details", _, %{assigns: %{request: nil}} = socket),
    do: {:noreply, assign(socket, :detail, nil)}

  def handle_event("toggle-removal", %{"id" => id}, socket) do
    if Map.has_key?(socket.assigns.records, id) do
      selected = socket.assigns.selected

      updated =
        if MapSet.member?(selected, id),
          do: MapSet.delete(selected, id),
          else: MapSet.put(selected, id)

      {:noreply, assign(socket, :selected, updated)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("open-removal", %{"id" => id}, %{assigns: %{request: nil}} = socket),
    do: {:noreply, open_removal(socket, [id])}

  def handle_event("remove-selection", _, %{assigns: %{request: nil}} = socket),
    do: {:noreply, open_removal(socket, socket.assigns.selected)}

  def handle_event("cancel-removal", %{"open" => false}, %{assigns: %{pending: nil}} = socket),
    do: {:noreply, assign(socket, :request, nil)}

  def handle_event("confirm-fields", %{"confirm" => values}, %{assigns: %{request: %{}}} = socket)
      when is_map(values) do
    {:noreply,
     update(socket, :request, fn request ->
       %{request | typed: values["typed"], checked: values["checked"] == "true"}
     end)}
  end

  def handle_event(
        "confirm-removal",
        _,
        %{assigns: %{request: %{} = request, pending: nil}} = socket
      ) do
    cond do
      !confirmation_valid?(request) ->
        {:noreply, socket}

      !socket.assigns.permitted ->
        {:noreply, refuse(socket)}

      true ->
        ref = make_ref()
        Process.send_after(self(), {:remove_records, ref}, 750)
        {:noreply, assign(socket, :pending, ref)}
    end
  end

  def handle_event("undo-removal", _, %{assigns: %{last_removed: entries}} = socket)
      when entries != [] do
    records = Enum.reduce(entries, socket.assigns.records, &Map.put(&2, &1.id, &1))

    {:noreply,
     assign(socket, records: records, last_removed: [], feedback: {:ok, "Records restored."})}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info({:remove_records, ref}, %{assigns: %{pending: ref, request: request}} = socket) do
    if socket.assigns.permitted &&
         Enum.all?(request.ids, &Map.has_key?(socket.assigns.records, &1)) do
      {:noreply, apply_removal(socket, request.ids)}
    else
      {:noreply, refuse(socket)}
    end
  end

  def handle_info({:remove_records, _}, socket), do: {:noreply, socket}

  defp open_removal(socket, selection) do
    ids = for id <- @order, id in selection && Map.has_key?(socket.assigns.records, id), do: id

    if ids == [] do
      socket
    else
      request = %{
        ids: ids,
        mode: socket.assigns.mode,
        phrase: if(length(ids) == 1, do: hd(ids), else: "REMOVE"),
        checked: false,
        typed: ""
      }

      assign(socket, request: request, feedback: nil)
    end
  end

  defp confirmation_valid?(%{mode: "checkbox", checked: checked}), do: checked
  defp confirmation_valid?(%{mode: "typed", typed: typed, phrase: phrase}), do: typed == phrase
  defp confirmation_valid?(_request), do: true

  defp refuse(socket) do
    assign(socket,
      request: nil,
      pending: nil,
      feedback: {:error, "The host refused removal. The records are still available."}
    )
  end

  defp apply_removal(socket, ids) do
    %{records: records, selected: selected, detail: detail} = socket.assigns
    removed = Enum.map(ids, &Map.fetch!(records, &1))

    assign(socket,
      records: Map.drop(records, ids),
      selected: MapSet.difference(selected, MapSet.new(ids)),
      detail: if(detail in ids, do: nil, else: detail),
      request: nil,
      pending: nil,
      last_removed: removed,
      feedback: {:ok, if(length(ids) == 1, do: "Record removed.", else: "Records removed.")}
    )
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        modes: @modes,
        placements: @placements,
        rows: for(id <- @order, record = assigns.records[id], do: record),
        current: assigns.records[assigns.detail],
        removable: assigns.request && confirmation_valid?(assigns.request)
      )

    ~H"""
    <section class="jidoka-preview jidoka-stack" id="record-details-example">
      <UI.Layout.page_header
        title="Inspect and remove records"
        description="Open a record and choose how to confirm a sample removal."
      />
      <UI.Layout.toolbar>
        <form id="detail-placement-form" phx-change="detail-placement">
          <UI.Field.input
            id="detail-placement"
            type="select"
            name="placement"
            label="Detail placement"
            value={@placement}
            options={@placements}
          />
        </form>
        <form id="removal-mode-form" phx-change="removal-mode">
          <UI.Field.input
            id="removal-mode"
            type="select"
            name="mode"
            label="Confirmation"
            value={@mode}
            options={@modes}
          />
        </form>
        <form id="removal-permission-form" phx-change="removal-permission">
          <UI.Field.input
            id="allow-removal"
            name="permitted"
            type="checkbox"
            label="Allow sample removal"
            checked={@permitted}
          />
        </form>
      </UI.Layout.toolbar>

      <UI.Feedback.alert
        :if={@feedback}
        id="record-removal-feedback"
        tone={if elem(@feedback, 0) == :error, do: "danger", else: "success"}
        urgency={if elem(@feedback, 0) == :error, do: "assertive", else: "polite"}
      >
        <p>{elem(@feedback, 1)}</p>
        <ul :if={@last_removed != [] && elem(@feedback, 0) == :ok} aria-label="Removed records">
          <li :for={record <- @last_removed}>{record.title} · {record.id}</li>
        </ul>
        <:actions :if={@last_removed != [] && elem(@feedback, 0) == :ok}>
          <UI.Button.button type="button" variant="secondary" phx-click="undo-removal">Undo</UI.Button.button>
        </:actions>
      </UI.Feedback.alert>

      <UI.Layout.panel title="Available records">
        <div class="jidoka-stack">
          <UI.Data.record_list :if={@rows != []} id="inspectable-records" aria-label="Sample records">
            <UI.Data.record_row :for={record <- @rows} id={"inspectable-#{record.id}"}>
              <:title>{record.title}</:title>
              <:meta>{record.kind} · {record.id}</:meta>
              <:actions>
                <UI.Table.selection_checkbox
                  id={"removal-select-#{record.id}"}
                  label={"Select " <> record.title}
                  checked={MapSet.member?(@selected, record.id)}
                  phx-click="toggle-removal"
                  phx-value-id={record.id}
                />
                <UI.Button.button
                  type="button"
                  variant="secondary"
                  aria-label={"Inspect " <> record.title}
                  phx-click="inspect-record"
                  phx-value-id={record.id}
                >Inspect</UI.Button.button>
              </:actions>
            </UI.Data.record_row>
          </UI.Data.record_list>
          <UI.Feedback.empty_state :if={@rows == []} title="No records remain" />
          <UI.Collection.bulk_action_bar count={MapSet.size(@selected)} label="Removal options">
            <UI.Button.button
              type="button"
              variant="danger"
              phx-click="remove-selection"
              disabled={MapSet.size(@selected) == 0}
            >Remove selected</UI.Button.button>
          </UI.Collection.bulk_action_bar>
        </div>
      </UI.Layout.panel>

      <.detail_panel :if={@current && @placement == "page"} record={@current} />

      <Drawer.drawer
        id="record-details-drawer"
        open={@current != nil && @placement == "drawer" && @request == nil}
        on_open_change="close-details"
      >
        <:title>Record details</:title>
        <.detail_panel :if={@current && @placement == "drawer"} record={@current} />
      </Drawer.drawer>

      <Dialog.dialog
        id="record-details-dialog"
        open={@current != nil && @placement == "dialog" && @request == nil}
        class="jidoka-chat-panel"
        data-side="center"
        on_open_change="close-details"
      >
        <:title>Record details</:title>
        <.detail_panel :if={@current && @placement == "dialog"} record={@current} />
      </Dialog.dialog>

      <UI.Review.confirmation_dialog
        id="record-removal-confirmation"
        title={if @request && length(@request.ids) > 1, do: "Remove records?", else: "Remove record?"}
        description="Removal affects the records in this review list. The host checks your permission before it changes the list."
        open={@request != nil}
        on_open_change="cancel-removal"
      >
        <div :if={@request} class="jidoka-stack">
          <UI.Feedback.alert
            :if={@request.mode == "warning"}
            id="record-removal-warning"
            tone="warning"
            title="Verify the record"
          >
            Removing a record takes it out of the current review list.
          </UI.Feedback.alert>
          <ul aria-label="Records to remove">
            <li :for={id <- @request.ids}>{@records[id].title} · {id}</li>
          </ul>
          <form
            :if={@request.mode in ["checkbox", "typed"]}
            id="record-removal-fields"
            phx-change="confirm-fields"
            phx-submit="confirm-removal"
          >
            <UI.Field.input
              :if={@request.mode == "checkbox"}
              id="remove-acknowledgement"
              name="confirm[checked]"
              label="I checked the listed records"
              type="checkbox"
              checked={@request.checked}
              disabled={@pending != nil}
            />
            <UI.Field.input
              :if={@request.mode == "typed"}
              id="remove-reference"
              name="confirm[typed]"
              label={"Type #{@request.phrase}"}
              value={@request.typed}
              disabled={@pending != nil}
            />
          </form>
          <UI.Feedback.progress :if={@pending} id="record-removal-progress" label="Removing records" />
        </div>
        <:actions>
          <UI.Button.button
            type="button"
            variant="secondary"
            data-close
            disabled={@pending != nil}
          >Cancel</UI.Button.button>
          <UI.Button.button
            type="button"
            variant="danger"
            phx-click="confirm-removal"
            disabled={!@removable || @pending != nil}
            loading={@pending != nil}
          >{if @pending, do: "Removing…", else: "Confirm removal"}</UI.Button.button>
        </:actions>
      </UI.Review.confirmation_dialog>
    </section>
    """
  end

  attr :record, :map, required: true

  defp detail_panel(assigns) do
    ~H"""
    <UI.RecordDetail.details
      id="selected-record-details"
      title={@record.title}
      title_level="h3"
      description={@record.description}
      initials={@record[:initials]}
      status={@record.status}
      tone={@record.tone}
    >
      <:fact label="Reference">{@record.id}</:fact>
      <:fact label="Record type">{@record.kind}</:fact>
      <:fact :for={{label, value} <- @record.facts} label={label}>{value}</:fact>
      <:fact :if={@record[:time]} label="Scheduled time">
        <UI.Content.local_time id="scheduled-record-time" value={@record.time} show_zone />
      </:fact>
      <:media :if={@record[:evidence]}>
        <UI.Content.code_block text={@record.evidence} />
      </:media>
      <:actions>
        <UI.Button.button type="button" variant="quiet" phx-click="close-details">Close details</UI.Button.button>
        <UI.Button.button
          type="button"
          variant="danger"
          phx-click="open-removal"
          phx-value-id={@record.id}
        >Remove record</UI.Button.button>
      </:actions>
    </UI.RecordDetail.details>
    """
  end
end
