defmodule JidokaUIStorybook.Navigation.SectionNavStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Jump between sections and mark the current one during scrolling."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <div class="jidoka-section-nav-demo">
        <UI.Navigation.section_nav id="example-section-nav" offset={110}>
          <:item section="section-prepare" label="Prepare" />
          <:item section="section-review" label="Review" />
          <:item section="section-publish" label="Publish" />
        </UI.Navigation.section_nav>
        <UI.Layout.panel id="section-prepare" title="Prepare">
          Collect source and checks.
        </UI.Layout.panel>
        <UI.Layout.panel id="section-review" title="Review">
          Record the decision on a revision.
        </UI.Layout.panel>
        <UI.Layout.panel id="section-publish" title="Publish">
          Check the release result.
        </UI.Layout.panel>
      </div>
    </div>
    """
  end
end
