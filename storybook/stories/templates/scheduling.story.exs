defmodule JidokaUIStorybook.SchedulingStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Calendar

  @first_date ~D[2026-11-01]
  @last_date ~D[2026-12-31]
  @sample_day ~D[2026-11-27]
  @unavailable [~D[2026-11-30], ~D[2026-12-25]]
  @presets [
    {"week", "Review week", {~D[2026-11-23], ~D[2026-11-29]}},
    {"month", "Review month", {@first_date, ~D[2026-11-30]}}
  ]

  def doc, do: "Set a date range and schedule a sample run within the available dates."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       range: {nil, nil},
       range_values: %{},
       range_month: @first_date,
       range_error: nil,
       range_result: nil,
       run_date: nil,
       run_month: @first_date,
       run_time: "09:00",
       run_errors: %{},
       run_result: nil
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("date-preset", %{"preset" => preset}, socket) do
    case Enum.find(@presets, fn {id, _, _} -> id == preset end) do
      {_, _, {start_date, _} = range} ->
        {:noreply,
         socket
         |> set_range(range)
         |> assign(:range_month, Date.beginning_of_month(start_date))}

      nil ->
        {:noreply, socket}
    end
  end

  def handle_event("pick-range-date", %{"date" => value}, socket) do
    case date_in_bounds(value) do
      {:ok, day} ->
        range =
          case socket.assigns.range do
            {%Date{} = start_date, nil} -> ordered_dates(start_date, day)
            _ -> {day, nil}
          end

        {:noreply, set_range(socket, range)}

      :error ->
        {:noreply, socket}
    end
  end

  def handle_event(
        "save-range",
        %{"range" => %{"start" => start, "end" => finish} = values},
        socket
      ) do
    case {date_in_bounds(start), date_in_bounds(finish)} do
      {{:ok, start_day}, {:ok, end_day}} ->
        if Date.compare(start_day, end_day) == :gt do
          {:noreply, range_error(socket, values, "End date must be on or after the start date.")}
        else
          {:noreply,
           socket
           |> set_range({start_day, end_day})
           |> assign(
             range_month: Date.beginning_of_month(start_day),
             range_result: Date.diff(end_day, start_day) + 1
           )}
        end

      _ ->
        {:noreply, range_error(socket, values, "Enter both dates within November and December.")}
    end
  end

  def handle_event("pick-run-date", %{"date" => value}, socket) do
    with {:ok, date} <- date_in_bounds(value),
         false <- date in @unavailable do
      {:noreply,
       assign(socket,
         run_date: date,
         run_month: Date.beginning_of_month(date),
         run_errors: Map.delete(socket.assigns.run_errors, :date),
         run_result: nil
       )}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("clear-run-date", _, socket),
    do: {:noreply, assign(socket, run_date: nil, run_result: nil)}

  def handle_event("range-month", %{"month" => month}, socket),
    do: {:noreply, set_month(socket, :range_month, month)}

  def handle_event("run-month", %{"month" => month}, socket),
    do: {:noreply, set_month(socket, :run_month, month)}

  def handle_event("schedule", %{"run" => %{"date" => date, "time" => time}}, socket)
      when is_binary(time) do
    socket = assign(socket, run_time: time, run_result: nil)

    case schedule_time(date, time) do
      {:ok, timestamp} ->
        {:noreply, assign(socket, run_errors: %{}, run_result: timestamp)}

      {:error, field, message} ->
        {:noreply, assign(socket, :run_errors, %{field => [message]})}
    end
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp date_in_bounds(value) when is_binary(value) do
    with {:ok, date} <- Date.from_iso8601(value),
         true <- Date.compare(date, @first_date) != :lt,
         true <- Date.compare(date, @last_date) != :gt do
      {:ok, date}
    else
      _ -> :error
    end
  end

  defp date_in_bounds(_), do: :error

  defp set_month(socket, field, value) do
    case date_in_bounds(value) do
      {:ok, date} -> assign(socket, field, Date.beginning_of_month(date))
      :error -> socket
    end
  end

  defp ordered_dates(first, second) do
    if Date.compare(first, second) == :gt, do: {second, first}, else: {first, second}
  end

  defp set_range(socket, {start_date, end_date} = range) do
    assign(socket,
      range: range,
      range_values: %{"start" => start_date, "end" => end_date},
      range_error: nil,
      range_result: nil
    )
  end

  defp range_error(socket, values, message) do
    assign(socket, range_values: values, range_error: message, range_result: nil)
  end

  defp schedule_time(date_value, time_value) do
    with {:ok, date} <- date_in_bounds(date_value),
         false <- date in @unavailable,
         {:ok, time} <- time_in_bounds(time_value) do
      {:ok, DateTime.new!(date, time, "Etc/UTC")}
    else
      :error -> {:error, :date, "Choose a date in the calendar."}
      true -> {:error, :date, "Choose an available date."}
      {:error, _} -> {:error, :time, "Choose a time from 09:00 to 17:00 UTC."}
    end
  end

  defp time_in_bounds(value) do
    value = if byte_size(value) == 5, do: value <> ":00", else: value

    with {:ok, time} <- Time.from_iso8601(value),
         true <- Time.compare(time, ~T[09:00:00]) != :lt,
         true <- Time.compare(time, ~T[17:00:00]) != :gt do
      {:ok, time}
    else
      _ -> {:error, :time_out_of_bounds}
    end
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        presets: @presets,
        first_date: @first_date,
        last_date: @last_date,
        sample_day: @sample_day,
        unavailable: @unavailable
      )

    ~H"""
    <section class="jidoka-preview jidoka-stack" id="scheduling-example">
      <UI.Layout.page_header
        title="Review scheduling"
        description="Set the reporting window and choose an available time for the next run."
      />
      <UI.Layout.panel title="Reporting window">
        <form id="reporting-window" phx-submit="save-range" class="jidoka-stack">
          <div class="jidoka-cluster">
            <UI.Button.button
              :for={{id, label, range} <- @presets}
              type="button"
              variant="secondary"
              phx-click="date-preset"
              phx-value-preset={id}
              aria-pressed={to_string(@range == range)}
            >{label}</UI.Button.button>
          </div>
          <Calendar.calendar
            id="reporting-calendar"
            label="Reporting dates"
            mode="range"
            month={@range_month}
            today={@sample_day}
            value={@range}
            min={@first_date}
            max={@last_date}
            on_select="pick-range-date"
            on_month_change="range-month"
          />
          <UI.Field.date_range
            id="reporting-range"
            name="range"
            label="Report dates"
            start_value={@range_values["start"]}
            end_value={@range_values["end"]}
            end_errors={List.wrap(@range_error)}
            min={@first_date}
            max={@last_date}
            required
          />
          <div><UI.Button.button type="submit">Apply dates</UI.Button.button></div>
          <p :if={@range_result} class="jidoka-field__help" role="status">
            Report covers {@range_result} {if @range_result == 1, do: "day", else: "days"}.
          </p>
        </form>
      </UI.Layout.panel>
      <UI.Layout.panel title="Schedule a run">
        <form id="schedule-run" phx-submit="schedule" class="jidoka-stack">
          <p class="jidoka-field__help">
            Run times are 09:00 to 17:00 UTC. November 30 and December 25 are unavailable.
          </p>
          <UI.DatePicker.date_picker
            id="schedule-date"
            name="run[date]"
            label="Run date"
            value={@run_date}
            month={@run_month}
            min={@first_date}
            max={@last_date}
            disabled_dates={@unavailable}
            errors={@run_errors[:date] || []}
            on_select="pick-run-date"
            on_month_change="run-month"
            on_clear="clear-run-date"
          />
          <UI.Field.input
            id="schedule-time"
            label="Run time (UTC)"
            name="run[time]"
            type="time"
            min="09:00"
            max="17:00"
            value={@run_time}
            errors={@run_errors[:time] || []}
            required
          />
          <div><UI.Button.button type="submit">Schedule sample run</UI.Button.button></div>
          <p :if={@run_result} id="schedule-result" class="jidoka-field__help" role="status">
            Sample run scheduled for <time datetime={DateTime.to_iso8601(@run_result)}>{Elixir.Calendar.strftime(
                @run_result,
                "%B %d, %Y at %H:%M UTC"
              )}</time>.
          </p>
        </form>
      </UI.Layout.panel>
    </section>
    """
  end
end
