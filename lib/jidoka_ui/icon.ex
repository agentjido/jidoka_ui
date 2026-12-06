defmodule Jidoka.UI.Icon do
  @moduledoc """
  Outline icons drawn as masks in the current text color.

  The set has one icon for each Jido object kind and each common action.
  See the [icon set decision](../../docs/decisions/2026-12-05-icon-set.md).
  """
  use Phoenix.Component

  @kinds ~w(agent evidence artifact decision retry thread tool run approval signal memory file source connector workflow)
  @actions ~w(copy edit delete stop play pause more external add close search filter undo send)

  @doc "The object kind icon names."
  def kinds, do: @kinds

  @doc "The action icon names."
  def actions, do: @actions

  @doc """
  Renders one icon. An icon without a `label` is decorative and hidden from
  assistive technology. Give a `label` when the icon is the only content.
  """
  attr(:name, :string, required: true, values: @kinds ++ @actions)
  attr(:size, :string, values: ~w(12 16 20 24 32), default: "16")
  attr(:label, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def icon(assigns) do
    ~H"""
    <span
      class={["jidoka-icon", @class]}
      data-icon={@name}
      data-jidoka-size={@size}
      style={"--jidoka-icon: var(--jidoka-icon-#{@name})"}
      role={@label && "img"}
      aria-label={@label}
      aria-hidden={if @label, do: nil, else: "true"}
      {@rest}
    ></span>
    """
  end
end
