defmodule JidokaUIStorybook.WorkQueueStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A sample queue with layered surfaces, one primary action, and status labels."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :reviewed, false)}
  end

  @impl Phoenix.LiveView
  def handle_event("mark_reviewed", _params, socket) do
    {:noreply, assign(socket, :reviewed, true)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview queue-preview jidoka-stack" aria-label="Work queue example">
      <UI.Layout.page_header title="Work queue">
        <:actions :if={!@reviewed}>
          <UI.Button.button phx-click="mark_reviewed">Mark reviewed</UI.Button.button>
        </:actions>
      </UI.Layout.page_header>
      <p class="queue-preview__summary" aria-live="polite">
        {if @reviewed, do: "No items need review.", else: "1 item needs review."}
      </p>
      <UI.Layout.panel>
        <UI.Data.record_list aria-label="Release work">
          <UI.Data.record_row>
            <:title>Verify release notes</:title>
            <:meta>REL-104 · Documentation</:meta>
            <:actions>
              <UI.Badge.badge tone={if @reviewed, do: "success", else: "warning"}>
                {if @reviewed, do: "Reviewed", else: "Needs review"}
              </UI.Badge.badge>
            </:actions>
          </UI.Data.record_row>
          <UI.Data.record_row>
            <:title>Run the preflight checks</:title>
            <:meta>REL-105 · CI</:meta>
            <:actions>
              <UI.Badge.badge tone="info">In progress</UI.Badge.badge>
            </:actions>
          </UI.Data.record_row>
          <UI.Data.record_row>
            <:title>Prepare the release branch</:title>
            <:meta>REL-106 · Source control</:meta>
            <:actions>
              <UI.Badge.badge tone="success">Complete</UI.Badge.badge>
            </:actions>
          </UI.Data.record_row>
        </UI.Data.record_list>
      </UI.Layout.panel>
    </section>
    """
  end
end
