defmodule JidokaUIStorybook.Components.BadgeVariantsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Badge

  def doc,
    do:
      "C2. Subtle, outline, and solid weights. Counters state the full meaning for screen readers. Labels can have a remove button that sends `value`."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 1rem; padding: 1rem;">
      <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
        <Badge.badge tone="success">Complete</Badge.badge>
        <Badge.badge tone="warning" weight="outline">Waiting</Badge.badge>
        <Badge.badge tone="danger" weight="solid">Failed</Badge.badge>
      </div>
      <p style="display: flex; gap: 0.5rem; align-items: center; margin: 0;">
        <span>Approvals</span>
        <Badge.counter count={4} label="waiting approvals" tone="info" />
        <span>Errors</span>
        <Badge.counter count={140} label="errors" tone="danger" />
      </p>
      <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
        <Badge.label value="prod" text="env: prod" tone="danger" on_remove="remove_label" />
        <Badge.label value="eval" text="eval" on_remove="remove_label" />
        <Badge.label value="locked" text="locked" />
      </div>
    </div>
    """
  end
end
