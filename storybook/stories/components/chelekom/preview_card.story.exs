defmodule JidokaUIStorybook.Chelekom.PreviewCardStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.PreviewCard, as: Example

  def doc, do: "Read a short preview when you hover or focus."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.preview_card id="example-preview" delay={150}>
        <:trigger><span>Deployment checklist</span></:trigger>
        <strong>Deployment checklist</strong>
        <p>Two checks passed. One check needs review.</p>
      </Example.preview_card>
    </div>
    """
  end
end
