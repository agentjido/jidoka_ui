defmodule JidokaUIStorybook.BlockLibraryStory do
  use PhoenixStorybook.Story, :example
  alias JidokaUIStorybook.LibraryBrowser

  @impl true
  def mount(_, session, socket), do: LibraryBrowser.start(socket, :blocks, session)

  @impl true
  defdelegate handle_event(event, params, socket), to: LibraryBrowser

  @impl true
  defdelegate render(assigns), to: LibraryBrowser
end
