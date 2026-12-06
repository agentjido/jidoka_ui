defmodule JidokaUIStorybook.Components.LoadNewerStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Feedback

  def doc,
    do:
      "C12. A stream does not move while the user reads. New items wait behind a Show newer control. Older items load with Load more. `on_load` receives `direction`."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 0.5rem; padding: 1rem; max-width: 32rem;">
      <Feedback.load_more
        id="signals-newer"
        direction="newer"
        count={12}
        noun="signals"
        on_load="load_signals"
      />
      <ol style="margin: 0;">
        <li>jido.agent.started</li>
        <li>jido.tool.called</li>
      </ol>
      <Feedback.load_more id="signals-older" noun="signals" on_load="load_signals" loading />
      <Feedback.load_more id="signals-end" noun="signals" on_load="load_signals" done />
    </div>
    """
  end
end
