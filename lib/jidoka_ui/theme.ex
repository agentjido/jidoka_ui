defmodule Jidoka.UI.Theme do
  @moduledoc "Color mode, palette, and density for a scoped part of an application."
  use Phoenix.Component

  @doc "Renders the three color modes as native radios. The host applies the selected mode."
  attr(:id, :string, required: true)
  attr(:name, :string, default: "mode")
  attr(:value, :string, values: ~w(system light dark), default: "system")
  attr(:label, :string, default: "Color mode")
  attr(:system_label, :string, default: "System")
  attr(:light_label, :string, default: "Light")
  attr(:dark_label, :string, default: "Dark")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def mode_switch(assigns) do
    ~H"""
    <Jidoka.UI.Controls.segmented_control
      id={@id}
      name={@name}
      label={@label}
      value={@value}
      options={[{@system_label, "system"}, {@light_label, "light"}, {@dark_label, "dark"}]}
      class={@class}
      {@rest}
    />
    """
  end

  @doc "Applies independent appearance settings. System mode follows the browser."
  attr(:mode, :string, values: ~w(system light dark), default: "system")

  attr(:palette, :string,
    values: ~w(standard ocean forest amethyst ember rosewood plum high-contrast colorblind),
    default: "standard"
  )

  attr(:density, :string, values: ~w(default compact), default: "default")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def scope(assigns) do
    ~H"""
    <div
      class={["jidoka-ui", "jidoka-theme", @class]}
      data-jidoka-theme={@mode}
      data-jidoka-palette={@palette}
      data-jidoka-density={@density}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
