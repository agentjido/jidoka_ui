defmodule JidokaUIStorybook.Foundations.TokensStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Tokens.Source

  def doc,
    do:
      "F1. One token source writes tokens.css, tokens.json, and the token page. Run mix jidoka_ui.tokens after a change."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    groups = Source.load()["color"] |> Enum.group_by(& &1["group"], & &1["name"])
    {:ok, assign(socket, groups: Enum.sort(groups))}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-component-preview jidoka-token-grid">
      <section
        :for={{group, names} <- @groups}
        aria-labelledby={"tokens-" <> String.replace(group, " ", "-")}
      >
        <h2 id={"tokens-" <> String.replace(group, " ", "-")} class="jidoka-caption">{group}</h2>
        <ul>
          <li :for={name <- names}>
            <span class="jidoka-token-swatch" style={"background: var(#{name})"} aria-hidden="true"></span>
            <code class="jidoka-id">{name}</code>
          </li>
        </ul>
      </section>
      <UI.Content.code_block text="mix jidoka_ui.tokens\nmix jidoka_ui.tokens --check\nmix jidoka_ui.contrast" />
    </div>
    """
  end
end
