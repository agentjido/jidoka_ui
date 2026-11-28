defmodule JidokaUIStorybook.Demo.Gervaz do
  @moduledoc """
  Gervaz adapter for the controls used by the table and form examples.

  Other controls use the Gervaz Tailwind adapter. Set this module as the
  `ui_adapter` in a Gervaz domain or resource.
  """
  use MishkaGervaz.Behaviours.UIAdapter

  alias Jidoka.UI
  alias MishkaGervaz.UIAdapters.Tailwind

  attr(:label, :string, default: nil)
  attr(:icon, :string, default: nil)
  attr(:type, :string, default: "button")
  attr(:variant, :atom, default: :default)
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(form name value))

  def button(%{label: label, icon: nil, variant: variant} = assigns)
      when is_binary(label) and label != "" and variant in [:default, :secondary, :primary] do
    assigns = assign(assigns, :rest, button_attributes(assigns))

    ~H"""
    <UI.Button.button
      variant={if @variant == :primary, do: "primary", else: "secondary"}
      type={@type}
      class={@class}
      disabled={@disabled}
      {@rest}
    >
      {@label}
    </UI.Button.button>
    """
  end

  def button(assigns) do
    Tailwind.button(
      assign(assigns, :rest, Map.put_new(button_attributes(assigns), :disabled, assigns.disabled))
    )
  end

  defp button_attributes(assigns) do
    Map.merge(
      %{
        "phx-click": assigns[:phx_click],
        "phx-target": assigns[:phx_target],
        "data-confirm": assigns[:data_confirm]
      },
      assigns.rest
    )
  end

  attr(:label, :any, required: true)
  attr(:class, :any, default: nil)
  attr(:tone, :string, default: "neutral")
  attr(:rest, :global)

  def badge(assigns) do
    ~H"""
    <UI.Badge.badge tone={@tone} class={@class} {@rest}>{@label}</UI.Badge.badge>
    """
  end

  def text_input(assigns) do
    if Enum.any?([:search, :prefix, :suffix, :icon], &assigns[&1]) do
      Tailwind.text_input(assigns)
    else
      ~H"""
      <UI.Field.input
        id={assigns[:id]}
        name={@name}
        value={@value}
        type={assigns[:type] || "text"}
        class={assigns[:class]}
        required={assigns[:required] || false}
        disabled={assigns[:disabled] || false}
        readonly={assigns[:readonly]}
        autocomplete={assigns[:autocomplete]}
        maxlength={assigns[:maxlength]}
        placeholder={assigns[:placeholder]}
        aria-label={assigns[:aria_label]}
        dir={assigns[:dir] || "auto"}
        phx-debounce={assigns[:phx_debounce] || assigns[:"phx-debounce"] || 300}
      />
      """
    end
  end

  def field_wrapper(assigns) do
    ~H"""
    <div class={["jidoka-field", assigns[:class]]}>
      <label :if={assigns[:label]} id={assigns[:label_id]} for={assigns[:field_name]}>
        {@label}<span :if={assigns[:required]} aria-hidden="true"> *</span>
      </label>
      {render_slot(@inner_block)}
      <p :if={assigns[:description]} class="jidoka-field__help">{@description}</p>
      <ul :if={assigns[:errors] not in [nil, []]} class="jidoka-field__errors" aria-live="polite">
        <li :for={error <- @errors}>{error}</li>
      </ul>
    </div>
    """
  end

  def field_group(%{label: label, collapsible: false, collapsed: false} = assigns)
      when is_binary(label) and label != "" do
    ~H"""
    <UI.Field.group label={@label} class={assigns[:class]}>
      <p :if={assigns[:description]} class="jidoka-field__help">{@description}</p>
      {render_slot(@inner_block)}
    </UI.Field.group>
    """
  end

  def field_group(assigns), do: Tailwind.field_group(assigns)
end
