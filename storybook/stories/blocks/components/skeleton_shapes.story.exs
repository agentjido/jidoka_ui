defmodule JidokaUIStorybook.Components.SkeletonShapesStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Feedback

  def doc,
    do:
      "C11. Each shape matches the component that loads. With `delay`, the skeleton waits 300ms so fast loads do not flash. Put `aria-busy` on the region."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div
      class="jidoka-ui"
      style="display: grid; gap: 1rem; padding: 1rem; max-width: 36rem;"
      aria-busy="true"
      aria-label="Loading run"
    >
      <div style="display: flex; gap: 0.5rem; align-items: center;">
        <Feedback.skeleton shape="avatar" />
        <Feedback.skeleton shape="text" style="--jidoka-skeleton-width: 12rem" />
      </div>
      <Feedback.skeleton shape="message" lines={3} />
      <Feedback.skeleton shape="card" lines={2} />
      <Feedback.skeleton shape="table" lines={4} delay />
    </div>
    """
  end
end
