defmodule Jidoka.UI.Controls do
  @moduledoc "Settings controls and searchable choices."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.{Combobox, SegmentedControl, Switch}

  @doc "Renders an on/off setting that can submit a form value."
  attr(:id, :string, required: true)
  attr(:name, :string, default: nil)
  attr(:label, :string, required: true)
  attr(:checked, :boolean, default: false)
  attr(:disabled, :boolean, default: false)
  attr(:readonly, :boolean, default: false)
  attr(:on_change, :string, default: nil, doc: "Sends the new boolean `checked` value.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec switch(map()) :: Phoenix.LiveView.Rendered.t()
  def switch(assigns) do
    ~H"""
    <Switch.switch
      id={@id}
      name={@name}
      checked={@checked}
      value="true"
      unchecked_value="false"
      disabled={@disabled}
      readonly={@readonly}
      on_change={@on_change}
      class={["jidoka-switch", @class]}
      input_class="jidoka-visually-hidden"
      {@rest}
    >
      {@label}
    </Switch.switch>
    """
  end

  @doc "Displays mutually exclusive choices as connected native radios."
  attr(:id, :string, required: true)
  attr(:name, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, :any, default: nil)

  attr(:options, :list,
    required: true,
    doc: "List of label/value pairs or maps with a disabled flag."
  )

  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec segmented_control(map()) :: Phoenix.LiveView.Rendered.t()
  def segmented_control(assigns) do
    ~H"""
    <SegmentedControl.segmented_control
      id={@id}
      name={@name}
      label={@label}
      value={@value}
      options={@options}
      disabled={@disabled}
      class={["jidoka-segmented", @class]}
      input_class="jidoka-visually-hidden"
      {@rest}
    />
    """
  end

  @doc """
  Selects one or more values from a local list. Pass a list as the value for
  multiple selections. The host owns the submitted value and option IDs.
  """
  attr(:id, :string, required: true)
  attr(:name, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, :any, default: nil)
  attr(:options, :list, default: [], doc: "List of string label/value pairs.")
  attr(:multiple, :boolean, default: false)
  attr(:creatable, :boolean, default: false)
  attr(:on_create, :string, default: nil, doc: "Receives the typed value.")
  attr(:on_change, :string, default: nil, doc: "Receives the selected value or values.")
  attr(:placeholder, :string, default: nil)
  attr(:description, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:empty_label, :string, default: "No matches")

  attr(:loading, :boolean,
    default: false,
    doc: "Show the async loading row while the host fetches options."
  )

  attr(:loading_label, :string, default: "Loading options")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :option do
    attr(:value, :string, required: true)
    attr(:group, :string)
    attr(:disabled, :boolean)
  end

  @spec combobox(map()) :: Phoenix.LiveView.Rendered.t()
  def combobox(assigns) do
    {aria, rest} = Map.split(assigns.rest, [:"aria-describedby", :"aria-invalid"])

    described_by =
      [
        assigns.description && "#{assigns.id}-help",
        assigns.errors != [] && "#{assigns.id}-errors",
        aria[:"aria-describedby"]
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assign(assigns,
        rest: rest,
        described_by: described_by != "" && described_by,
        invalid: if(assigns.errors == [], do: aria[:"aria-invalid"], else: "true")
      )

    ~H"""
    <div class={["jidoka-field", @class]}>
      <label id={@id <> "-label"} for={@id <> "-input"}>{@label}</label>
      <Combobox.combobox
        id={@id}
        name={@name}
        value={@value}
        multiple={@multiple}
        creatable={@creatable}
        on_create={@on_create}
        on_change={@on_change}
        placeholder={@placeholder}
        data-jidoka-label={@id <> "-label"}
        data-jidoka-describedby={@described_by}
        data-jidoka-invalid={@invalid && to_string(@invalid)}
        class="jidoka-combobox"
        input_class="jidoka-input"
        clear
        trigger
        auto_highlight
        {@rest}
      >
        <:option :for={{label, value} <- @options} value={value}>{label}</:option>
        <:option
          :for={option <- @option}
          value={option.value}
          group={option[:group]}
          disabled={option[:disabled] || false}
        >
          {render_slot(option)}
        </:option>
        <:empty>{@empty_label}</:empty>
      </Combobox.combobox>
      <p role="status" class="jidoka-combobox__loading" data-loading={@loading && "true"}>
        <span :if={@loading} class="jidoka-button__spinner" aria-hidden="true"></span>
        {if @loading, do: @loading_label}
      </p>
      <p :if={@description} id={@id <> "-help"} class="jidoka-field__help">{@description}</p>
      <ul :if={@errors != []} id={@id <> "-errors"} class="jidoka-field__errors">
        <li :for={error <- @errors}>{error}</li>
      </ul>
    </div>
    """
  end

  @doc "Lists form errors with optional links that move the user to each field."
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Check the form")

  attr(:focus, :boolean,
    default: false,
    doc: "Move focus to the summary when it shows errors, such as after a failed submit."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :error do
    attr(:field_id, :string)
  end

  @spec validation_summary(map()) :: Phoenix.LiveView.Rendered.t()
  def validation_summary(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-validation", @class]} aria-live="polite" {@rest}>
      <div
        :if={@error != []}
        id={@id <> "-errors"}
        tabindex={@focus && "-1"}
        phx-mounted={@focus && Phoenix.LiveView.JS.focus()}
      >
        <strong>{@title}</strong>
        <ul>
          <li :for={error <- @error}>
            <a :if={error[:field_id]} href={"##{error.field_id}"}>{render_slot(error)}</a>
            <span :if={!error[:field_id]}>{render_slot(error)}</span>
          </li>
        </ul>
      </div>
    </div>
    """
  end
end
