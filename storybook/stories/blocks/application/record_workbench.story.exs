defmodule JidokaUIStorybook.RecordWorkbenchStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  @records [
    %{id: "notes", title: "Review release notes", state: "needs-review"},
    %{id: "checks", title: "Run package checks", state: "ready"}
  ]
  @views [{"All records", "all"}, {"Needs review", "needs-review"}, {"Ready", "ready"}]

  def doc, do: "Apply a saved filter and choose records for a bulk action."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       view: "all",
       views: @views,
       records: @records,
       selected: MapSet.new(),
       notice: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("choose-view", %{"view" => view}, socket)
      when view in ["all", "needs-review", "ready"] do
    records = Enum.filter(@records, &(view == "all" || &1.state == view))
    eligible = MapSet.new(records, & &1.id)
    selected = MapSet.intersection(socket.assigns.selected, eligible)
    {:noreply, assign(socket, view: view, records: records, selected: selected, notice: nil)}
  end

  def handle_event("select-record", %{"id" => id}, socket) do
    selected = socket.assigns.selected

    selected =
      cond do
        MapSet.member?(selected, id) -> MapSet.delete(selected, id)
        Enum.any?(socket.assigns.records, &(&1.id == id)) -> MapSet.put(selected, id)
        true -> selected
      end

    {:noreply, assign(socket, selected: selected, notice: nil)}
  end

  def handle_event("review-selected", _, socket) do
    count = MapSet.size(socket.assigns.selected)
    notice = "Prepared #{count} #{if count == 1, do: "record", else: "records"} for review."
    {:noreply, assign(socket, notice: notice)}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview">
      <UI.Layout.panel>
        <UI.Collection.record_workbench label="Release records" count={MapSet.size(@selected)}>
          <:filters>
            <UI.Collection.saved_view_picker
              id="release-record-view"
              value={@view}
              views={@views}
              on_select="choose-view"
            />
          </:filters>
          <:summary>
            {length(@records)} {if length(@records) == 1, do: "record", else: "records"} · {Enum.find_value(
              @views,
              fn {label, id} -> if id == @view, do: label end
            )}
          </:summary>
          <UI.Data.record_list aria-label="Release work">
            <UI.Data.record_row :for={record <- @records}>
              <:title>{record.title}</:title>
              <:actions>
                <UI.Table.selection_checkbox
                  id={"review-" <> record.id}
                  label={"Select " <> record.title}
                  checked={MapSet.member?(@selected, record.id)}
                  phx-click="select-record"
                  phx-value-id={record.id}
                />
              </:actions>
            </UI.Data.record_row>
          </UI.Data.record_list>
          <:actions>
            <UI.Button.button
              variant="secondary"
              phx-click="review-selected"
              disabled={MapSet.size(@selected) == 0}
            >
              Review selected
            </UI.Button.button>
          </:actions>
        </UI.Collection.record_workbench>
        <p :if={@notice} role="status">{@notice}</p>
      </UI.Layout.panel>
    </div>
    """
  end
end
