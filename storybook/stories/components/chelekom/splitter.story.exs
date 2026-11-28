defmodule JidokaUIStorybook.Chelekom.SplitterStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Splitter, as: Example
  alias Jidoka.UI

  def doc, do: "Resize the inspector with a pointer or arrow keys."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.splitter
        id="example-splitter"
        default_size={60}
        min={30}
        max={75}
        label="Inspector width"
      >
        <:first>
          <UI.Layout.panel title="Records">The current case list.</UI.Layout.panel>
        </:first>
        <:second>
          <UI.Layout.panel title="Evidence" surface="well">
            The selected case details.
          </UI.Layout.panel>
        </:second>
      </Example.splitter>
    </div>
    """
  end
end
