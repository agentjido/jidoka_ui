defmodule JidokaUIStorybook.Marketing.LogoCloudStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "A row of named integrations or partners."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <UI.Marketing.logo_cloud title="Built with">
        <:logo name="Elixir" />
        <:logo name="Phoenix" />
        <:logo name="Jido" />
      </UI.Marketing.logo_cloud>
    </div>
    """
  end
end
