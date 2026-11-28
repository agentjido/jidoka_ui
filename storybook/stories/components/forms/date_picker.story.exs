defmodule JidokaUIStorybook.Forms.DatePickerStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.DatePicker

  def doc, do: "Pick a bounded date from a calendar. The host controls the value and month."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, date: nil, month: ~D[2026-11-01])}

  @impl Phoenix.LiveView
  def handle_event("pick-date", %{"date" => date}, socket) do
    date = Date.from_iso8601!(date)
    {:noreply, assign(socket, date: date, month: Date.beginning_of_month(date))}
  end

  def handle_event("change-month", %{"month" => month}, socket) do
    {:noreply, assign(socket, :month, Date.from_iso8601!(month))}
  end

  def handle_event("clear-date", _, socket), do: {:noreply, assign(socket, :date, nil)}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <DatePicker.date_picker
        id="example-date"
        name="release[date]"
        label="Release date"
        value={@date}
        month={@month}
        min={~D[2026-11-01]}
        max={~D[2026-12-31]}
        on_select="pick-date"
        on_month_change="change-month"
        on_clear="clear-date"
      />
    </div>
    """
  end
end
