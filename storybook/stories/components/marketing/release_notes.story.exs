defmodule JidokaUIStorybook.Marketing.ReleaseNotesStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Document changes with linkable release entries."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.release_notes title="Release notes">
        <:release
          version="0.4.0"
          published_on={~D[2026-11-26]}
          id="review-queue-release"
          title="Review queues"
        >
          <p>Group pending requests by target environment.</p>
        </:release>
        <:release version="0.3.0" published_on={~D[2026-11-19]} title="Revision checks" />
      </UI.Marketing.release_notes>
    </div>
    """
  end
end
