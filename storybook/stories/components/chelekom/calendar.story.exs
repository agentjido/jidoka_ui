defmodule JidokaUIStorybook.Chelekom.CalendarStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Calendar, as: Example

  def doc, do: "Select a date and move between months."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok, assign(socket, month: ~D[2026-11-01], date: ~D[2026-11-26])}
  end

  @impl Phoenix.LiveView
  def handle_event("pick", %{"date" => date}, socket),
    do: {:noreply, assign(socket, :date, Date.from_iso8601!(date))}

  def handle_event("month", %{"month" => month}, socket),
    do: {:noreply, assign(socket, :month, Date.from_iso8601!(month))}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.calendar
        id="example-calendar"
        month={@month}
        value={@date}
        on_select="pick"
        on_month_change="month"
      />
      <p>Selected date: {@date}</p>
    </div>
    """
  end
end
