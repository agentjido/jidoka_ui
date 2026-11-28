defmodule JidokaUIStorybook.Marketing.FeatureGridStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A responsive group of named features."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.feature_grid title="Release operations">
        <:item title="Evidence" description="Read the check results." icon="↳" />
        <:item title="Approvals" description="Review one revision." icon="✓" />
      </UI.Marketing.feature_grid>
    </div>
    """
  end
end
