defmodule JidokaUIStorybook.Marketing.MediaFrameStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Provide a caption for product media."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.media_frame caption="Example workspace with one release awaiting review.">
        <UI.Layout.panel title="Release queue" title_level="h3">
          <UI.Badge.badge tone="warning">Needs review</UI.Badge.badge>
        </UI.Layout.panel>
      </UI.Marketing.media_frame>
    </div>
    """
  end
end
