defmodule JidokaUIStorybook.Chelekom.ChipStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Chip, as: Component

  def doc, do: "Use native checkbox chips for filters."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <div class="jidoka-actions">
        <Component.chip id="chip-open" type="checkbox" name="states[]" value="open" checked>
          Open
        </Component.chip>
        <Component.chip id="chip-closed" type="checkbox" name="states[]" value="closed">
          Closed
        </Component.chip>
        <Component.chip id="chip-archived" type="checkbox" name="states[]" value="archived" disabled>
          Archived
        </Component.chip>
      </div>
    </div>
    """
  end
end
