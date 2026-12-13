defmodule JidokaUIStorybook.ClearButtonStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI

  def doc, do: "Clear the search text and keep focus in the search field."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <UI.Field.input_group>
      <UI.Field.input id="find-release" name="search" label="Search releases" value="Version 1" />
      <:suffix>
        <UI.Field.clear_button id="clear-release" input="find-release" label="Clear search" />
      </:suffix>
    </UI.Field.input_group>
    """
  end
end
