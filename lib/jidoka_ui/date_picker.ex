defmodule Jidoka.UI.DatePicker do
  @moduledoc "A calendar popover with a host-controlled date and a native form value."
  use Phoenix.Component

  alias Jidoka.UI.{Chelekom.Calendar, Navigation}

  @doc """
  Selects a single calendar date. The host assigns the selected Date and displayed month
  after receiving calendar events. The input submits an ISO date or an empty string.
  """
  attr(:id, :string, required: true)
  attr(:name, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, Date, default: nil)
  attr(:month, Date, default: nil)
  attr(:min, Date, default: nil)
  attr(:max, Date, default: nil)
  attr(:disabled_dates, :list, default: [])
  attr(:on_select, :string, required: true, doc: "Receives a date as an ISO string.")
  attr(:on_month_change, :string, required: true, doc: "Receives a month as an ISO date.")

  attr(:on_clear, :string,
    default: nil,
    doc: "Requests an empty date selection. Sends no date value."
  )

  attr(:format, :string, default: "%Y-%m-%d")
  attr(:placeholder, :string, default: "Choose a date")
  attr(:clear_label, :string, default: "Clear date")
  attr(:disabled, :boolean, default: false)
  attr(:errors, :list, default: [])
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec date_picker(map()) :: Phoenix.LiveView.Rendered.t()
  def date_picker(assigns) do
    error_id = assigns.id <> "-errors"

    assigns =
      assign(assigns,
        error_id: error_id,
        trigger_attrs: %{
          id: assigns.id <> "-trigger",
          disabled: assigns.disabled,
          "aria-describedby": if(assigns.errors != [], do: error_id),
          "aria-invalid": if(assigns.errors != [], do: "true")
        }
      )

    ~H"""
    <div id={@id} class={["jidoka-date-picker", "jidoka-field", @class]} {@rest}>
      <input
        type="hidden"
        name={@name}
        value={@value && Date.to_iso8601(@value)}
        disabled={@disabled}
      />
      <span class="jidoka-date-picker__label">{@label}</span>
      <Navigation.popover
        id={@id <> "-popover"}
        title={@label}
        align="start"
        trigger_attrs={@trigger_attrs}
        class="jidoka-date-picker__popover"
      >
        <:trigger>
          <span class="chelekom-visually-hidden">{@label} - </span>
          {if @value, do: Elixir.Calendar.strftime(@value, @format), else: @placeholder}
        </:trigger>
        <Calendar.calendar
          id={@id <> "-calendar"}
          label={@label}
          value={@value}
          month={@month}
          min={@min}
          max={@max}
          disabled_dates={@disabled_dates}
          on_select={@on_select}
          on_month_change={@on_month_change}
        />
        <Jidoka.UI.Button.button :if={@on_clear && @value} variant="quiet" phx-click={@on_clear}>
          {@clear_label}
        </Jidoka.UI.Button.button>
      </Navigation.popover>
      <ul :if={@errors != []} id={@error_id} class="jidoka-field__errors">
        <li :for={error <- @errors}>{error}</li>
      </ul>
    </div>
    """
  end
end
