defmodule JidokaUIStorybook.Components.ToastActionsStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "C9. Toasts stack up to `limit` and pause on hover and focus. A toast with an action stays until the user acts (`duration` 0). Use the assertive region only for blocking errors."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="min-height: 16rem;">
      <Jidoka.UI.Feedback.toast_region id="run-toasts" limit={3}>
        <:toast tone="success" title="Run 42 complete">3 files changed.</:toast>
        <:toast
          tone="danger"
          title="Run 43 failed"
          action="Retry"
          on_action="retry_run"
          value="run-43"
          duration={0}
        >
          web.fetch timed out.
        </:toast>
      </Jidoka.UI.Feedback.toast_region>
    </div>
    """
  end
end
