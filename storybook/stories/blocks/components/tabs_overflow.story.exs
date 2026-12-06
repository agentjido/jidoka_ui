defmodule JidokaUIStorybook.Components.TabsOverflowStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "C13. Tabs scroll when they overflow. Counters name what they count. With `lazy`, only the active panel renders; the host sets `value` after `on_change`."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="padding: 1rem; max-width: 26rem;">
      <Jidoka.UI.Navigation.tabs id="run-tabs" value="trace" on_change="set_tab" lazy>
        <:tab value="overview" label="Overview">Summary of run 42.</:tab>
        <:tab value="trace" label="Trace" count={18} count_label="spans">The trace loads here.</:tab>
        <:tab value="approvals" label="Approvals" count={2} count_label="waiting approvals">
          Two approvals wait.
        </:tab>
        <:tab value="artifacts" label="Artifacts">Artifacts.</:tab>
        <:tab value="memory" label="Memory">Memory.</:tab>
      </Jidoka.UI.Navigation.tabs>
    </div>
    """
  end
end
