defmodule JidokaUIStorybook.Marketing.SectionStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "An accessible section with width and surface options."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.section
        title="Release notes"
        description="Changes for workspace operators."
        tone="muted"
        width="narrow"
      >
        <UI.Marketing.prose>
          <p>Each decision now records the reviewed revision.</p>
        </UI.Marketing.prose>
      </UI.Marketing.section>
    </div>
    """
  end
end
