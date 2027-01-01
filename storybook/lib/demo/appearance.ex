defmodule JidokaUIStorybook.Demo.Appearance do
  @moduledoc false
  use Phoenix.Component
  alias Jidoka.UI.Theme

  @studio %{
    "version" => 1,
    "base" => "plum",
    "id" => "studio",
    "light" => %{
      "accent" => "#005f58",
      "accent-hover" => "#004b45",
      "on-accent" => "#ffffff",
      "accent-ink" => "#005f58",
      "focus" => "#006b64"
    },
    "dark" => %{
      "accent" => "#007e72",
      "accent-hover" => "#006459",
      "on-accent" => "#ffffff",
      "accent-ink" => "#78e2d3",
      "focus" => "#78e2d3"
    }
  }

  def studio, do: @studio

  @palettes Theme.palettes() ++ ["studio"]
  @modes ~w(light dark system)
  @densities ~w(default compact)
  @typography ~w(default compact)

  def initial(palette) do
    %{palette: palette, mode: "light", density: "default", typography: "default"}
  end

  def change(
        %{"palette" => palette, "mode" => mode, "density" => density, "typography" => typography},
        socket
      )
      when palette in @palettes and mode in @modes and density in @densities and
             typography in @typography do
    {:noreply,
     assign(socket, :appearance, %{
       palette: palette,
       mode: mode,
       density: density,
       typography: typography
     })}
  end

  def change(_, socket), do: {:noreply, socket}

  defp option_label(:palette, "studio"), do: "Studio (custom)"
  defp option_label(:palette, id), do: Theme.palette_label(id)
  defp option_label(_, value), do: String.capitalize(value)

  attr(:settings, :map, required: true)

  def controls(assigns) do
    assigns =
      assign(assigns, :choices, [
        {"Mode", :mode, @modes},
        {"Palette", :palette, @palettes},
        {"Density", :density, @densities},
        {"Typography", :typography, @typography}
      ])

    ~H"""
    <form
      class="jidoka-actions preview-settings"
      phx-change="appearance"
      aria-label="Preview settings"
    >
      <select
        :for={{label, key, options} <- @choices}
        name={key}
        aria-label={"Preview " <> String.downcase(label)}
        class="jidoka-input"
      >
        <option :for={value <- options} value={value} selected={@settings[key] == value}>
          {if key in [:density, :typography], do: label <> " · "}{option_label(key, value)}
        </option>
      </select>
    </form>
    """
  end

  attr(:settings, :map, required: true)
  attr(:class, :string, default: nil)
  slot(:inner_block, required: true)

  def preview(assigns) do
    ~H"""
    <Theme.scope
      mode={@settings.mode}
      density={@settings.density}
      typography={@settings.typography}
      palette={@settings.palette}
      custom={if @settings.palette == "studio", do: studio()}
      class={@class}
    >
      {render_slot(@inner_block)}
    </Theme.scope>
    """
  end
end
