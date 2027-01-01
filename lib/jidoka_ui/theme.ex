defmodule Jidoka.UI.Theme do
  @moduledoc "Color mode, palette, density and typography for a scoped part of an application."
  use Phoenix.Component

  alias Jidoka.UI.Theme.Palette

  @palettes Jidoka.UI.Tokens.Stylesheet.palettes()
  @default_palette hd(@palettes)

  @doc "Returns the preset used by an unconfigured scope."
  @spec default_palette() :: String.t()
  def default_palette, do: @default_palette

  @doc "Returns preset names in display order, with the default first."
  @spec palettes() :: [String.t()]
  def palettes, do: @palettes

  @doc "Returns the display name for a palette ID in a theme selector."
  @spec palette_label(String.t()) :: String.t()
  def palette_label("slate-graphite"), do: "Slate Graphite"
  def palette_label(id), do: id |> String.replace("-", " ") |> String.capitalize()

  @doc "Validates a version 1 custom theme map or JSON document, including both modes."
  defdelegate validate(document), to: Palette

  @doc "Lists the editable color roles."
  defdelegate roles(), to: Palette

  @doc "Returns editable preset colors for a mode."
  defdelegate colors(base, mode), to: Palette

  @doc "Returns scoped CSS declarations for a validated host stylesheet."
  @spec declarations(map() | String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def declarations(document) do
    with {:ok, doc} <- validate(document), do: {:ok, Palette.declarations(doc)}
  end

  @doc """
  Applies the editor's `theme` fields to a draft. Changing base starts a new copy.
  Returns the draft even when a color needs correction. Use validate/1 before saving.
  """
  @spec edit(map(), map()) :: {:ok, map()} | {:error, String.t()}
  def edit(%{"base" => previous}, %{"base" => base, "id" => id} = params)
      when base in @palettes and is_binary(id) and byte_size(id) <= 48 do
    doc = %{"version" => 1, "base" => base, "id" => id}

    Enum.reduce_while(~w(light dark), {:ok, doc}, fn mode, {:ok, doc} ->
      preset = colors(base, mode)
      fields = if previous == base, do: params[mode], else: %{}

      if is_map(fields) and Enum.all?(Map.take(fields, roles()), &valid_color_field?/1) do
        overrides =
          color_overrides(fields, preset)

        {:cont, {:ok, Map.put(doc, mode, overrides)}}
      else
        {:halt, {:error, "Check the colors for #{mode} mode."}}
      end
    end)
  end

  def edit(_, _), do: {:error, "Choose a preset and enter a name of up to 48 characters."}

  defp valid_color_field?({_, value}) do
    is_binary(value) and byte_size(value) <= 7 and Regex.match?(~r/\A#[a-fA-F0-9]{6}\z/, value)
  end

  defp color_overrides(fields, preset) do
    fields
    |> Map.take(roles())
    |> Map.reject(fn {k, v} ->
      String.downcase(v) == String.downcase(preset[k])
    end)
  end

  @doc """
  Shows a copy of a preset with editable light and dark colors. The host owns the
  draft, last valid preview and saved value. Pass the submitted fields to edit/2.
  """
  attr(:id, :string, required: true)
  attr(:draft, :map, required: true)
  attr(:on_change, :any, required: true, doc: "Preview the theme fields.")
  attr(:on_save, :any, required: true, doc: "Revalidate and store the theme fields.")
  attr(:error, :string, default: nil)
  attr(:target, :any, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)

  @spec editor(map()) :: Phoenix.LiveView.Rendered.t()
  def editor(assigns) do
    assigns =
      assign(assigns,
        presets: Enum.map(@palettes, &{palette_label(&1), &1}),
        labels: [
          {"accent", "Accent"},
          {"accent-hover", "Hover"},
          {"on-accent", "Button text"},
          {"accent-ink", "Link text"},
          {"focus", "Focus ring"}
        ]
      )

    ~H"""
    <form
      id={@id}
      phx-change={@on_change}
      phx-submit={@on_save}
      phx-target={@target}
      class={["jidoka-theme-editor jidoka-stack", @class]}
      {@rest}
    >
      <div class="jidoka-theme-editor__fields">
        <Jidoka.UI.Field.input
          type="select"
          id={@id <> "-base"}
          label="Base palette"
          name="theme[base]"
          value={@draft["base"]}
          options={@presets}
          description="Changing the preset resets both color sets."
        />
        <Jidoka.UI.Field.input
          id={@id <> "-name"}
          label="Theme ID"
          name="theme[id]"
          value={@draft["id"]}
          maxlength={48}
          required
          description="Use lowercase letters, digits and hyphens."
        />
      </div>
      <fieldset :for={mode <- ~w(light dark)}>
        <legend>{String.capitalize(mode)} mode</legend>
        <div class="jidoka-theme-editor__fields">
          <label :for={{key, label} <- @labels} for={"#{@id}-#{mode}-#{key}"}>
            {label}
            <input
              id={"#{@id}-#{mode}-#{key}"}
              type="color"
              name={"theme[#{mode}][#{key}]"}
              value={@draft[mode][key] || colors(@draft["base"], mode)[key]}
            />
          </label>
        </div>
      </fieldset>
      <p :if={@error} id={@id <> "-error"} role="alert" class="jidoka-field__errors">{@error}</p>
      <div class="jidoka-actions">
        <Jidoka.UI.Button.button type="submit" variant="primary" disabled={@error != nil}>Save theme</Jidoka.UI.Button.button>
        {render_slot(@actions)}
      </div>
    </form>
    """
  end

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

  @spec mode_switch(map()) :: Phoenix.LiveView.Rendered.t()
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
    values: @palettes,
    default: @default_palette
  )

  attr(:custom, :map,
    default: nil,
    doc: "A validated custom theme. Invalid data falls back to palette."
  )

  attr(:density, :string, values: ~w(default compact), default: "default")

  attr(:typography, :string,
    values: ~w(default compact),
    default: "default",
    doc:
      "Compact uses the control type size for body text. Spacing and control sizes stay the same."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec scope(map()) :: Phoenix.LiveView.Rendered.t()
  def scope(assigns) do
    assigns = scope_settings(assigns)

    ~H"""
    <div
      data-jidoka-custom={@custom_id}
      class={["jidoka-ui", "jidoka-theme", @class]}
      data-jidoka-theme={@mode}
      data-jidoka-palette={@palette}
      data-jidoka-density={@density}
      data-jidoka-typography={@typography}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp scope_settings(assigns) do
    default = if assigns.palette in @palettes, do: assigns.palette, else: @default_palette

    case assigns.custom && validate(assigns.custom) do
      {:ok, doc} ->
        css = Palette.declarations(doc)
        rest = Map.update(assigns.rest, :style, css, fn style -> [style || "", ";", css] end)
        assign(assigns, palette: doc["base"], custom_id: doc["id"], rest: rest)

      _ ->
        assign(assigns, palette: default, custom_id: nil)
    end
  end
end
