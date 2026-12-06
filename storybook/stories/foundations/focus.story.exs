defmodule JidokaUIStorybook.Foundations.FocusStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc,
    do:
      "F6. Focus width, offset, and an inset ring. Table cells, rows, and list rows use the inset ring. Press Tab to see it."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <UI.Button.button variant="secondary">Outside ring</UI.Button.button>
      <UI.Table.table label="Focus inside rows" density="compact">
        <thead>
          <tr>
            <th scope="col">Run</th><th scope="col" data-type="number">Steps</th>
          </tr>
        </thead>
        <tbody>
          <tr tabindex="0">
            <th scope="row">Nightly sync</th><td data-type="number">14</td>
          </tr>
          <tr tabindex="0">
            <th scope="row">Release check</th><td data-type="number">9</td>
          </tr>
        </tbody>
      </UI.Table.table>
    </div>
    """
  end
end
