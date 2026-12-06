defmodule JidokaUIStorybook.Foundations.SurfacesStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "F8. Four surface levels. In dark mode each level is lighter, so nested panels stay distinct."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <div class="jidoka-surface-demo" data-jidoka-surface="1">
        <code>--jidoka-surface-1</code>
        page
        <div class="jidoka-surface-demo" data-jidoka-surface="2">
          <code>--jidoka-surface-2</code>
          panel
          <div class="jidoka-surface-demo" data-jidoka-surface="3">
            <code>--jidoka-surface-3</code>
            nested panel
            <div class="jidoka-surface-demo" data-jidoka-surface="4">
              <code>--jidoka-surface-4</code> inset
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end
end
