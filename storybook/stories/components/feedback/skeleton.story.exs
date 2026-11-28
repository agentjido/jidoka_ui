defmodule JidokaUIStorybook.Feedback.SkeletonStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Reserve space while the host loads evidence."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <div role="status" aria-busy="true" aria-label="Loading evidence" class="jidoka-stack">
        <UI.Feedback.skeleton shape="circle" />
        <UI.Feedback.skeleton style="--jidoka-skeleton-width: 55%" />
        <UI.Feedback.skeleton shape="block" />
      </div>
    </div>
    """
  end
end
