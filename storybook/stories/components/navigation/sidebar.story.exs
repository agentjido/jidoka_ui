defmodule JidokaUIStorybook.Navigation.SidebarStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Group links and mark the active route."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Navigation.sidebar label="Release workspace">
        <:header><strong>Release Desk</strong></:header>
        <:item label="Queue" href="#queue" group="Workspace" icon="≡" current>
          <UI.Badge.badge tone="warning">2 pending</UI.Badge.badge>
        </:item>
        <:item label="History" href="#history" group="Workspace" icon="↳" />
        <:item label="Settings" href="#settings" group="Admin" icon="⚙" />
      </UI.Navigation.sidebar>
    </div>
    """
  end
end
