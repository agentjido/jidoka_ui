defmodule JidokaUIStorybook.Foundations.IconsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc,
    do:
      "F9. One outline icon set at 16 and 20 px: one icon for each object kind and action. Icons draw in the current text color."

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, kinds: UI.Icon.kinds(), actions: UI.Icon.actions())

    ~H"""
    <div class="jidoka-preview jidoka-component-preview">
      <section :for={{title, names} <- [{"Object kinds", @kinds}, {"Actions", @actions}]}>
        <h2 class="jidoka-caption">{title}</h2>
        <ul class="jidoka-icon-grid">
          <li :for={name <- names}>
            <UI.Icon.icon name={name} size="16" />
            <UI.Icon.icon name={name} size="20" />
            <code>{name}</code>
          </li>
        </ul>
      </section>
    </div>
    """
  end
end
