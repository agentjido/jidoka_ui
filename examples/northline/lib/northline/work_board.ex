defmodule Northline.WorkBoard do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [push_event: 3]

  alias Jidoka.UI
  alias Northline.{RecordPages, WorkItems}

  def event(socket, "board-filter", %{"board" => %{"assignee" => filter}}) do
    ids = Enum.map(RecordPages.assignable(socket.assigns.team), & &1.id)

    if filter in ["all", "unassigned" | ids],
      do: assign(socket, :board_filter, filter),
      else: socket
  end

  def event(socket, "board-move", %{"id" => id, "to" => target}) do
    items = socket.assigns.work_items

    target =
      Enum.find_value(WorkItems.statuses(), fn {key, _, _} ->
        if to_string(key) == target, do: key
      end)

    with %{status: status} = item <- Enum.find(items, &(&1.id == id)),
         true <- Enum.any?(transitions(status), fn {key, _} -> key == target end) do
      {label, _} = WorkItems.status(target)
      items = Enum.map(items, &if(&1.id == id, do: %{&1 | status: target}, else: &1))

      socket
      |> assign(work_items: items, board_notice: "#{item.title}. Status is now #{label}.")
      |> push_event("board-focus-card", %{id: "board-" <> id})
    else
      _ -> socket
    end
  end

  def event(socket, _, _), do: socket

  defp transitions(:ready), do: [in_progress: "Start"]
  defp transitions(:in_progress), do: [done: "Mark done", ready: "Move back"]
  defp transitions(:done), do: [in_progress: "Reopen"]

  attr :items, :list, required: true
  attr :team, :list, required: true
  attr :filter, :string, required: true
  attr :notice, :string, required: true

  def page(assigns) do
    items =
      assigns.items
      |> Enum.filter(fn item ->
        assigns.filter in ["all", item.assignee || "unassigned"]
      end)
      |> WorkItems.scheduled()
      |> Enum.group_by(& &1.status)

    assigns =
      assign(assigns,
        columns:
          for(
            {status, label, tone} <- WorkItems.statuses(),
            do: {status, label, tone, Map.get(items, status, [])}
          ),
        options:
          [{"All team members", "all"}, {"Unassigned", "unassigned"}] ++
            Enum.map(RecordPages.assignable(assigns.team), &{&1.name, &1.id})
      )

    ~H"""
    <UI.Layout.page_header
      title="Operations work board"
      description="Track fulfillment, stock, and support tasks."
    >
      <:actions>
        <UI.Navigation.link patch="/calendar" variant="secondary">Open calendar</UI.Navigation.link>
      </:actions>
    </UI.Layout.page_header>
    <.form
      :let={filter}
      for={to_form(%{"assignee" => @filter}, as: :board)}
      id="work-board-filter"
      phx-change="board-filter"
    >
      <UI.Field.input type="select" field={filter[:assignee]} label="Assignee" options={@options} />
    </.form>
    <p role="status" class="jidoka-visually-hidden">{@notice}</p>
    <div class="work-board">
      <section
        :for={{status, label, tone, tasks} <- @columns}
        aria-labelledby={"board-column-" <> to_string(status)}
      >
        <div class="work-board-column-heading">
          <h2 id={"board-column-" <> to_string(status)}>{label}</h2>
          <UI.Badge.badge tone={tone}>
            {length(tasks)} {if(length(tasks) == 1, do: "task", else: "tasks")}
          </UI.Badge.badge>
        </div>
        <div class="work-board-cards">
          <p :if={tasks == []} class="record-empty">No tasks here.</p>
          <.work_card :for={item <- tasks} item={item} team={@team} />
        </div>
      </section>
    </div>
    """
  end

  attr :item, :map, required: true
  attr :team, :list, required: true

  defp work_card(assigns) do
    ~H"""
    <UI.Layout.panel class="work-board-card">
      <h3 id={"board-" <> @item.id} tabindex="-1">{@item.title}</h3>
      <p class="record-empty">{WorkItems.assignee_name(@team, @item.assignee)}</p>
      <UI.Navigation.link patch={"/calendar?date=#{@item.date}#work-day"}>
        {Calendar.strftime(@item.date, "%b %-d")} · {WorkItems.time_label(@item.time)} CT
      </UI.Navigation.link>
      <div :if={@item.link}>
        <UI.Navigation.link patch={elem(@item.link, 1)}>{elem(@item.link, 0)}</UI.Navigation.link>
      </div>
      <UI.Layout.toolbar class="work-board-actions">
        <UI.Button.button
          :for={{target, action} <- transitions(@item.status)}
          variant={if(target == :ready, do: "quiet", else: "secondary")}
          phx-click="board-move"
          phx-value-id={@item.id}
          phx-value-to={target}
          aria-label={action <> " " <> @item.title}
        >{action}</UI.Button.button>
      </UI.Layout.toolbar>
    </UI.Layout.panel>
    """
  end
end
