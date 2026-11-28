defmodule JidokaUIStorybook.Chelekom.SelectStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Select, as: Example

  def doc, do: "Select an option from named groups."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.select id="example-select" name="route" label="Execution route" value="managed">
        <:option value="managed" group="Hosted">Managed</:option>
        <:option value="batch" group="Hosted">Batch</:option>
        <:option value="local" group="Local">Local CLI</:option>
        <:option value="offline" group="Local" disabled>Offline</:option>
      </Example.select>
    </div>
    """
  end
end
