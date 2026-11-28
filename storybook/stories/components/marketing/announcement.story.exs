defmodule JidokaUIStorybook.Marketing.AnnouncementStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A short update with an optional action."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.announcement>
        Release review is available in the example app.
        <:action><UI.Navigation.link href="#release">See what changed</UI.Navigation.link></:action>
      </UI.Marketing.announcement>
    </div>
    """
  end
end
