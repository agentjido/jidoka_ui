defmodule JidokaUIStorybook.Chelekom.TabsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Tabs, as: Example

  def doc, do: "Switch between panels with arrow keys."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.tabs id="example-tabs" default_value="summary">
        <:tab value="summary">Summary</:tab>
        <:tab value="evidence">Evidence</:tab>
        <:tab value="private" disabled>Private</:tab>
        <:panel value="summary">Two checks completed.</:panel>
        <:panel value="evidence">Deployment log and test report.</:panel>
        <:panel value="private">Restricted details.</:panel>
      </Example.tabs>
    </div>
    """
  end
end
