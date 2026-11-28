defmodule JidokaUIStorybook.ContactBlockStory do
  use PhoenixStorybook.Story, :example

  alias JidokaUIStorybook.Demo.Contact

  def doc,
    do:
      "Connect the form to a host submit event or POST endpoint. The sample shows errors and success."

  def extra_sources, do: ["../../../lib/demo/contact.ex"]

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <.live_component module={Contact} id="marketing-contact-block" />
    """
  end
end
