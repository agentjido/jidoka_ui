defmodule Jidoka.UI.Directory do
  @moduledoc "Tool discovery components with host-owned actions and state."

  use Phoenix.Component

  alias Jidoka.UI.{Badge, Feedback, Layout}

  @doc "Shows a tool, its capabilities, and the actions the host makes available."
  attr(:id, :string, default: nil)
  attr(:name, :string, required: true)
  attr(:category, :string, required: true)
  attr(:description, :string, required: true)
  attr(:capabilities, :list, default: [])
  attr(:state, :string, values: ~w(ready running warning unknown), default: "ready")
  attr(:availability, :string, required: true)
  attr(:title_level, :string, values: ~w(h2 h3 h4), default: "h3")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:media, doc: "Optional thumbnail or decorative icon.")
  slot(:actions, doc: "Host-provided actions, such as opening or selecting the tool.")

  @spec tool_card(map()) :: Phoenix.LiveView.Rendered.t()
  def tool_card(assigns) do
    ~H"""
    <Layout.panel
      id={@id}
      title={@name}
      title_level={@title_level}
      class={["jidoka-tool-card", @class]}
      {@rest}
    >
      <div class="jidoka-stack">
        <div :if={@media != []} class="jidoka-tool-card__media">{render_slot(@media)}</div>
        <div class="jidoka-actions">
          <Badge.badge>{@category}</Badge.badge>
          <Feedback.status_indicator state={@state} label={@availability} />
        </div>
        <p>{@description}</p>
        <ul :if={@capabilities != []} class="jidoka-tool-card__capabilities" aria-label="Capabilities">
          <li :for={capability <- @capabilities}>
            <Badge.badge>{capability}</Badge.badge>
          </li>
        </ul>
        <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
      </div>
    </Layout.panel>
    """
  end
end
