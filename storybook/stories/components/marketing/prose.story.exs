defmodule JidokaUIStorybook.Marketing.ProseStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A readable type scale for editorial content."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.prose>
        <h2>How release approvals work</h2>
        <p>
          Review the evidence for the proposed revision. After approval, the app can run the requested action.
        </p>
        <ul>
          <li>Inspect the package contents.</li><li>Check the release notes.</li>
        </ul>
      </UI.Marketing.prose>
    </div>
    """
  end
end
