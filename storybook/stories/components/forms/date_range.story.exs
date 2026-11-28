defmodule JidokaUIStorybook.Forms.DateRangeStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Posts two bounded ISO dates in a nested form group."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Field.date_range
        id="activity-range"
        name="activity[range]"
        label="Activity dates"
        start_value={~D[2026-11-15]}
        end_value={~D[2026-11-26]}
        min={~D[2026-11-01]}
        max={~D[2026-11-30]}
      />
    </div>
    """
  end
end
