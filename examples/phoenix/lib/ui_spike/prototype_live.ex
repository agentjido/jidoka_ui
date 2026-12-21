defmodule UISpike.PrototypeLive do
  use Phoenix.LiveView

  alias Jidoka.UI

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, completed: false)}
  end

  @impl true
  def handle_event("complete", _params, socket) do
    {:noreply, assign(socket, completed: true)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <UI.Theme.scope mode="system" density="compact">
      <UI.Layout.shell class="prototype-shell">
        <:brand>UI Prototype</:brand>
        <UI.Layout.page_header title="Tasks" />
        <UI.Layout.panel>
          <UI.Data.record_list aria-label="Tasks">
            <UI.Data.record_row>
              <:title>Review sample item</:title>
              <:meta>
                <span role="status">
                  <UI.Badge.badge tone={if @completed, do: "success", else: "neutral"}>
                    {if @completed, do: "Complete", else: "Ready"}
                  </UI.Badge.badge>
                </span>
              </:meta>
              <:actions>
                <UI.Button.button phx-click="complete" disabled={@completed}>
                  Mark complete
                </UI.Button.button>
              </:actions>
            </UI.Data.record_row>
          </UI.Data.record_list>
        </UI.Layout.panel>
      </UI.Layout.shell>
    </UI.Theme.scope>
    """
  end
end
