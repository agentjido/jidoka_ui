defmodule Northline.OperationsCalendar do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [push_event: 3, push_patch: 2, put_flash: 3]

  alias Jidoka.UI
  alias Northline.{RecordPages, WorkItems}

  @first ~D[2026-01-01]
  @last ~D[2027-12-31]
  @sample_day ~D[2026-11-27]
  @weekdays ~w(Monday Tuesday Wednesday Thursday Friday Saturday Sunday)

  def day(value) do
    case valid_day(value || "") do
      {:ok, date} -> date
      :error -> @sample_day
    end
  end

  defp valid_day(value) when is_binary(value) do
    with {:ok, date} <- Date.from_iso8601(value),
         true <- in_range?(date) do
      {:ok, date}
    else
      _ -> :error
    end
  end

  defp valid_day(_), do: :error

  defp in_range?(date), do: Date.compare(date, @first) != :lt && Date.compare(date, @last) != :gt

  def event(socket, "calendar-new", _) do
    params = %{
      "title" => "",
      "date" => Date.to_iso8601(socket.assigns.calendar_day),
      "time" => "09:00",
      "assignee" => ""
    }

    open_editor(socket, nil, params)
  end

  def event(socket, "calendar-edit", %{"id" => id}) do
    case Enum.find(socket.assigns.work_items, &(&1.id == id)) do
      nil ->
        socket

      task ->
        params = %{
          "title" => task.title,
          "date" => Date.to_iso8601(task.date),
          "time" => Calendar.strftime(task.time, "%H:%M"),
          "assignee" => task.assignee || ""
        }

        open_editor(socket, task, params)
    end
  end

  def event(socket, "calendar-cancel", _), do: assign(socket, :calendar_editor, nil)

  def event(%{assigns: %{calendar_editor: nil}} = socket, "calendar-save", _), do: socket

  def event(socket, "calendar-save", %{"schedule" => params}) do
    %{calendar_editor: editor, work_items: items, team: team, calendar_day: selected} =
      socket.assigns

    params = Map.take(params, ~w(title date time assignee))
    task = editor.task

    case validate(params, items, team, task && task.id) do
      {:ok, fields} ->
        items =
          if task do
            Enum.map(items, fn item ->
              if item.id == task.id, do: Map.merge(item, fields), else: item
            end)
          else
            id = "WK-#{System.unique_integer([:positive, :monotonic]) + 100}"
            [Map.merge(fields, %{id: id, status: :ready, link: nil}) | items]
          end

        socket = assign(socket, work_items: items, calendar_editor: nil)

        if selected == fields.date do
          socket |> put_flash(:info, "Schedule saved") |> push_event("calendar-focus-day", %{})
        else
          socket |> put_flash(:info, "Schedule saved") |> push_patch(to: path(fields.date))
        end

      {:error, errors} ->
        socket
        |> assign(:calendar_editor, %{editor | params: params, errors: errors})
        |> push_event("calendar-focus-editor", %{})
    end
  end

  def event(socket, _, _), do: socket

  defp open_editor(socket, task, params) do
    socket
    |> assign(:calendar_editor, %{task: task, params: params, errors: []})
    |> push_event("calendar-focus-editor", %{})
  end

  defp validate(params, items, team, id) do
    title = String.trim(params["title"] || "")
    date = valid_day(params["date"] || "")
    time = Time.from_iso8601((params["time"] || "") <> ":00")
    assignee = params["assignee"]
    assignee_ids = Enum.map(RecordPages.assignable(team), & &1.id)

    errors =
      Enum.filter(
        [
          {:title, "Enter a title with 1 to 80 characters.", String.length(title) in 1..80},
          {:date, "Use a date in 2026 or 2027.", match?({:ok, _}, date)},
          {:time, "Enter a start time.", match?({:ok, _}, time)},
          {:assignee, "Select an active team member or Unassigned.",
           assignee in ["" | assignee_ids]}
        ],
        fn {_, _, valid?} -> !valid? end
      )

    case errors do
      [] ->
        {:ok, date} = date
        {:ok, time} = time

        if assignee != "" &&
             Enum.any?(
               items,
               &(&1.id != id && &1.date == date && &1.time == time && &1.assignee == assignee)
             ) do
          {:error, [time: {"This person already has work at that time.", []}]}
        else
          {:ok,
           %{
             title: title,
             date: date,
             time: time,
             assignee: if(assignee == "", do: nil, else: assignee)
           }}
        end

      errors ->
        {:error, Enum.map(errors, fn {field, error, _} -> {field, {error, []}} end)}
    end
  end

  attr :day, :any, required: true
  attr :items, :list, required: true
  attr :team, :list, required: true
  attr :editor, :map, default: nil

  def page(assigns) do
    month = Date.beginning_of_month(assigns.day)
    last = Date.end_of_month(month)

    grid =
      Date.range(Date.beginning_of_week(month), Date.end_of_week(last)) |> Enum.chunk_every(7)

    grouped = assigns.items |> WorkItems.scheduled() |> Enum.group_by(& &1.date)
    agenda = for day <- Date.range(month, last), items = grouped[day], do: {day, items}

    assigns =
      assign(assigns,
        month: month,
        previous: if(month != @first, do: Date.add(month, -1) |> Date.beginning_of_month()),
        next: if(last != @last, do: Date.add(last, 1)),
        sample: @sample_day,
        weekdays: @weekdays,
        grid: grid,
        agenda: agenda,
        grouped: grouped,
        selected_items: Map.get(grouped, assigns.day, [])
      )

    ~H"""
    <UI.Layout.page_header
      title="Operations calendar"
      description="Plan shipment cutoffs, stock counts, and agent reviews."
    >
      <:actions>
        <UI.Navigation.link patch="/work-board" variant="secondary">Open work board</UI.Navigation.link>
        <UI.Button.button phx-click="calendar-new">Schedule work</UI.Button.button>
      </:actions>
    </UI.Layout.page_header>
    <.editor :if={@editor} editor={@editor} team={@team} />

    <UI.Layout.panel class="northline-calendar">
      <div class="northline-calendar-controls">
        <div>
          <h2>{Calendar.strftime(@month, "%B %Y")}</h2><p class="muted">Times are Central.</p>
        </div>
        <UI.Button.group label="Calendar month">
          <UI.Navigation.link
            :if={@previous}
            patch={path(@previous)}
            variant="secondary"
            aria-label="Previous month"
          >←</UI.Navigation.link>
          <UI.Navigation.link patch={path(@sample)} variant="secondary">Sample date</UI.Navigation.link>
          <UI.Navigation.link
            :if={@next}
            patch={path(@next)}
            variant="secondary"
            aria-label="Next month"
          >→</UI.Navigation.link>
        </UI.Button.group>
      </div>

      <table class="northline-month" aria-label={Calendar.strftime(@month, "%B %Y schedule")}>
        <thead>
          <tr>
            <th :for={day <- @weekdays} scope="col">{String.slice(day, 0, 3)}</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={week <- @grid}>
            <td :for={date <- week} data-outside={to_string(date.month != @month.month)}>
              <.calendar_day date={date} selected={@day} items={Map.get(@grouped, date, [])} />
            </td>
          </tr>
        </tbody>
      </table>

      <div class="northline-month-agenda">
        <h3>Month agenda</h3>
        <p :if={@agenda == []} class="muted">There is no work on the schedule for this month.</p>
        <UI.Data.record_list :if={@agenda != []} aria-label="Scheduled days">
          <UI.Data.record_row :for={{date, items} <- @agenda}>
            <:title>
              <UI.Navigation.link patch={path(date)} current={date == @day}>{WorkItems.date_label(
                date
              )}</UI.Navigation.link>
            </:title>
            <:meta>{length(items)} scheduled</:meta>
            <ul>
              <li :for={item <- items}>{WorkItems.time_label(item.time)} · {item.title}</li>
            </ul>
          </UI.Data.record_row>
        </UI.Data.record_list>
      </div>
    </UI.Layout.panel>

    <UI.Layout.panel title={WorkItems.date_label(@day)} id="work-day" tabindex="-1">
      <UI.Feedback.empty_state :if={@selected_items == []} title="No work scheduled" variant="inline" />
      <UI.Data.record_list :if={@selected_items != []} aria-label="Work scheduled for this day">
        <UI.Data.record_row :for={item <- @selected_items}>
          <:title>{item.title}</:title>
          <:meta>
            {WorkItems.time_label(item.time)} · {WorkItems.assignee_name(@team, item.assignee)}
          </:meta>
          <UI.Navigation.link :if={item.link} patch={elem(item.link, 1)}>{elem(item.link, 0)}</UI.Navigation.link>
          <:actions>
            <UI.Badge.badge tone={elem(WorkItems.status(item.status), 1)}>
              {elem(WorkItems.status(item.status), 0)}
            </UI.Badge.badge>
            <UI.Button.button
              variant="quiet"
              phx-click="calendar-edit"
              phx-value-id={item.id}
              aria-label={"Edit " <> item.title}
            >Edit</UI.Button.button>
          </:actions>
        </UI.Data.record_row>
      </UI.Data.record_list>
    </UI.Layout.panel>
    """
  end

  attr :date, :any, required: true
  attr :selected, :any, required: true
  attr :items, :list, required: true

  defp calendar_day(assigns) do
    ~H"""
    <UI.Navigation.link
      :if={in_range?(@date)}
      patch={path(@date)}
      current={@date == @selected}
      aria-label={Calendar.strftime(@date, "%A, %B %-d, %Y") <> ", #{length(@items)} scheduled"}
    >
      <strong>{@date.day}</strong>
      <span :for={item <- Enum.take(@items, 2)} class="northline-calendar-item" title={item.title}>{item.title}</span>
      <span :if={length(@items) > 2} class="muted">+{length(@items) - 2} more</span>
    </UI.Navigation.link>
    """
  end

  attr :editor, :map, required: true
  attr :team, :list, required: true

  defp editor(assigns) do
    assigns =
      assign(assigns,
        form:
          to_form(assigns.editor.params,
            as: :schedule,
            id: "work-schedule",
            errors: assigns.editor.errors,
            action: :validate
          ),
        assignees: [
          {"Unassigned", ""} | Enum.map(RecordPages.assignable(assigns.team), &{&1.name, &1.id})
        ],
        first_date: Date.to_iso8601(@first),
        last_date: Date.to_iso8601(@last)
      )

    ~H"""
    <UI.Layout.panel title={if @editor.task, do: "Edit scheduled work", else: "Schedule work"}>
      <.form for={@form} id="work-schedule" phx-submit="calendar-save" novalidate>
        <div class="northline-schedule-fields">
          <UI.Field.input field={@form[:title]} label="Title" maxlength="80" required />
          <UI.Field.input
            field={@form[:assignee]}
            label="Assignee"
            type="select"
            options={@assignees}
          />
          <UI.Field.input
            field={@form[:date]}
            label="Date"
            type="date"
            min={@first_date}
            max={@last_date}
            required
          />
          <UI.Field.input field={@form[:time]} label="Time (CT)" type="time" required />
        </div>
        <UI.Layout.toolbar class="northline-schedule-actions">
          <UI.Button.button type="submit">Save schedule</UI.Button.button>
          <UI.Button.button variant="quiet" phx-click="calendar-cancel">Cancel</UI.Button.button>
        </UI.Layout.toolbar>
      </.form>
    </UI.Layout.panel>
    """
  end

  defp path(date), do: "/calendar?date=" <> Date.to_iso8601(date)
end
