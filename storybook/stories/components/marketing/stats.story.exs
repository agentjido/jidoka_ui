defmodule JidokaUIStorybook.Marketing.StatsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A description list of product measures."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.stats title="This release">
        <:metric label="Passed checks" value="12" />
        <:metric label="Reviewers" value="3" />
      </UI.Marketing.stats>
    </div>
    """
  end
end
