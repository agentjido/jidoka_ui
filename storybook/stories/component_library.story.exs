defmodule JidokaUIStorybook.ComponentLibraryStory do
  use PhoenixStorybook.Story, :example
  alias JidokaUIStorybook.LibraryBrowser

  @impl true
  def mount(_, session, socket), do: LibraryBrowser.start(socket, :components, session)

  @impl true
  defdelegate handle_event(event, params, socket), to: LibraryBrowser

  @impl true
  defdelegate render(assigns), to: LibraryBrowser
end
