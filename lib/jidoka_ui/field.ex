defmodule Jidoka.UI.Field do
  @moduledoc "Native form controls with labels, help text, and validation messages."
  use Phoenix.Component

  alias Jidoka.UI.Button
  alias Phoenix.LiveView.JS

  @doc "Groups a single labeled control with extra text or actions. The caller names the control."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:prefix)
  slot(:suffix)
  slot(:inner_block, required: true)

  def input_group(assigns) do
    ~H"""
    <div class={["jidoka-input-group", @class]} {@rest}>
      <div :if={@prefix != []} class="jidoka-input-group__addon">{render_slot(@prefix)}</div>
      <div class="jidoka-input-group__control">{render_slot(@inner_block)}</div>
      <div :if={@suffix != []} class="jidoka-input-group__addon">{render_slot(@suffix)}</div>
    </div>
    """
  end

  @doc "Shows a password field with a local reveal control. The host receives the usual form value."
  attr(:field, Phoenix.HTML.FormField, required: true)
  attr(:id, :string, default: nil)
  attr(:label, :string, default: "Password")
  attr(:description, :string, default: nil)
  attr(:autocomplete, :string, default: "current-password")
  attr(:minlength, :integer, default: nil)
  attr(:disabled, :boolean, default: false)
  attr(:required, :boolean, default: false)
  attr(:class, :any, default: nil)

  def password_input(assigns) do
    assigns = assign(assigns, :control_id, assigns.id || assigns.field.id)

    ~H"""
    <.input_group class={@class}>
      <.input
        field={@field}
        id={@control_id}
        label={@label}
        description={@description}
        type="password"
        value=""
        autocomplete={@autocomplete}
        minlength={@minlength}
        disabled={@disabled}
        required={@required}
      />
      <:suffix>
        <Button.button
          id={@control_id <> "-toggle"}
          class="jidoka-password-toggle"
          variant="secondary"
          aria-label={"Show #{String.downcase(@label)}"}
          aria-controls={@control_id}
          aria-pressed="false"
          disabled={@disabled}
          phx-click={
            JS.toggle_attribute({"type", "password", "text"}, to: "##{@control_id}")
            |> JS.toggle_attribute({"aria-pressed", "true", "false"})
          }
        >
          <span data-show>Show</span><span data-hide>Hide</span>
        </Button.button>
      </:suffix>
    </.input_group>
    """
  end

  @doc "Clears a text field by ID and returns focus to it. A change event still reaches the host form."
  attr(:id, :string, required: true)
  attr(:input, :string, required: true)
  attr(:label, :string, default: "Clear")
  attr(:disabled, :boolean, default: false)

  def clear_button(assigns) do
    ~H"""
    <Button.button
      id={@id}
      variant="secondary"
      phx-hook="JidokaClearField"
      aria-controls={@input}
      disabled={@disabled}
    >{@label}</Button.button>
    """
  end

  @doc "Posts two ISO dates as name[start] and name[end]. Validate their order in the host."
  attr(:id, :string, required: true)
  attr(:name, :string, required: true)
  attr(:label, :string, required: true)
  attr(:start_label, :string, default: "Start date")
  attr(:end_label, :string, default: "End date")
  attr(:start_value, :any, default: nil, doc: "Date or ISO date string.")
  attr(:end_value, :any, default: nil, doc: "Date or ISO date string.")
  attr(:min, :any, default: nil)
  attr(:max, :any, default: nil)
  attr(:start_errors, :list, default: [])
  attr(:end_errors, :list, default: [])
  attr(:required, :boolean, default: false)
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def date_range(assigns) do
    ~H"""
    <fieldset id={@id} disabled={@disabled} class={["jidoka-date-range", @class]} {@rest}>
      <legend>{@label}</legend>
      <div class="jidoka-date-range__fields">
        <.input
          id={@id <> "-start"}
          name={@name <> "[start]"}
          label={@start_label}
          type="date"
          value={@start_value}
          min={@min}
          max={@max}
          required={@required}
          errors={@start_errors}
        />
        <.input
          id={@id <> "-end"}
          name={@name <> "[end]"}
          label={@end_label}
          type="date"
          value={@end_value}
          min={@min}
          max={@max}
          required={@required}
          errors={@end_errors}
        />
      </div>
    </fieldset>
    """
  end

  @doc "Selects a language in a native field. Supply BCP 47 tags and translated option labels."
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)
  attr(:label, :string, default: "Language")
  attr(:description, :string, default: nil)
  attr(:value, :string, default: nil)
  attr(:errors, :list, default: nil)
  attr(:required, :boolean, default: false)
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(form))

  slot :locale, required: true do
    attr(:tag, :string, required: true)
    attr(:label, :string, required: true)
    attr(:disabled, :boolean)
  end

  def locale_select(assigns) do
    options =
      Enum.map(assigns.locale, fn locale ->
        [key: locale.label, value: locale.tag, lang: locale.tag, disabled: locale[:disabled]]
      end)

    assigns = assign(assigns, :options, options)

    ~H"""
    <.input
      field={@field}
      id={@id}
      name={@name}
      type="select"
      label={@label}
      description={@description}
      value={@value}
      options={@options}
      errors={@errors}
      required={@required}
      disabled={@disabled}
      class={@class}
      {@rest}
    />
    """
  end

  @doc "Renders a field from explicit values or a Phoenix form field."
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)

  attr(:label, :string,
    default: nil,
    doc: "Visible label. An external label can name the control instead."
  )

  attr(:description, :string, default: nil)
  attr(:type, :string, default: "text")
  attr(:value, :any, default: nil)
  attr(:errors, :list, default: nil)
  attr(:options, :list, default: [])
  attr(:prompt, :string, default: nil)
  attr(:checked, :boolean, default: nil)
  attr(:disabled, :boolean, default: false)
  attr(:required, :boolean, default: false)

  attr(:optional, :boolean,
    default: false,
    doc: "Adds \"(optional)\" to the label. Mark optional fields, not required ones."
  )

  attr(:counter, :boolean,
    default: false,
    doc: "Shows the character count. Give `maxlength` to show the limit."
  )

  attr(:loading, :boolean, default: false, doc: "Shows a busy indicator in the control.")
  attr(:class, :any, default: nil, doc: "Extra classes on the field wrapper.")
  attr(:control_class, :any, default: nil, doc: "Extra classes on the native control.")

  slot(:leading,
    doc: "A decorative visual or short text before the value, such as an icon or a unit."
  )

  slot(:trailing, doc: "A decorative visual or short text after the value.")

  attr(:rest, :global,
    include:
      ~w(accept autocomplete capture form list max maxlength min minlength multiple pattern placeholder readonly rows step)
  )

  def input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns
    |> assign(
      field: nil,
      id: assigns.id || field.id,
      name: assigns.name || field.name,
      value: if(is_nil(assigns.value), do: field.value, else: assigns.value),
      errors: assigns.errors || field_errors(field)
    )
    |> input()
  end

  def input(assigns) do
    assigns =
      assigns
      |> assign(errors: assigns.errors || [])
      |> assign_new(:control_id, fn -> assigns.id || assigns.name end)

    assigns =
      assigns
      |> assign_new(:leading, fn -> [] end)
      |> assign_new(:trailing, fn -> [] end)
      |> assign_new(:optional, fn -> false end)
      |> assign_new(:counter, fn -> false end)
      |> assign_new(:loading, fn -> false end)

    assigns =
      assign(assigns,
        described_by: described_by(assigns),
        adorned: assigns.leading != [] or assigns.trailing != [] or assigns.loading
      )

    ~H"""
    <input
      :if={@type == "hidden"}
      type="hidden"
      id={@control_id}
      name={@name}
      value={@value}
      class={@control_class}
      {@rest}
    />
    <div :if={@type != "hidden"} class={["jidoka-field", @class]}>
      <label
        :if={@label}
        for={@control_id}
        class={@type in ["checkbox", "radio"] && "jidoka-field__choice"}
      >
        <.control :if={@type in ["checkbox", "radio"]} {assigns} />
        {@label}<span :if={@optional} class="jidoka-field__optional"> (optional)</span>
      </label>
      <div
        :if={(!@label or @type not in ["checkbox", "radio"]) and @adorned}
        class="jidoka-input-adorned"
        data-loading={@loading}
      >
        <span :if={@leading != []} class="jidoka-input-adorned__leading" aria-hidden="true">
          {render_slot(@leading)}
        </span>
        <.control {assigns} />
        <span :if={@trailing != []} class="jidoka-input-adorned__trailing" aria-hidden="true">
          {render_slot(@trailing)}
        </span>
        <span :if={@loading} class="jidoka-input-adorned__loader" role="status">
          <span class="jidoka-button__spinner" aria-hidden="true"></span>
          <span class="jidoka-visually-hidden">Loading</span>
        </span>
      </div>
      <.control :if={(!@label or @type not in ["checkbox", "radio"]) and !@adorned} {assigns} />
      <p :if={@description} id={"#{@control_id}-help"} class="jidoka-field__help">{@description}</p>
      <p
        :if={@counter}
        id={"#{@control_id}-count"}
        class="jidoka-field__count jidoka-numeric"
        data-over={over_limit?(@value, @rest[:maxlength]) && "true"}
      >
        {count_text(@value, @rest[:maxlength])}
      </p>
      <ul :if={@errors != []} id={"#{@control_id}-errors"} class="jidoka-field__errors">
        <li :for={error <- @errors}>{error}</li>
      </ul>
    </div>
    """
  end

  defp control(assigns) do
    ~H"""
    <select
      :if={@type == "select"}
      id={@control_id}
      name={@name}
      class={["jidoka-input", @control_class]}
      disabled={@disabled}
      required={@required}
      aria-invalid={@errors != [] && "true"}
      aria-describedby={@described_by}
      {@rest}
    >
      <option :if={@prompt} value="">{@prompt}</option>
      {Phoenix.HTML.Form.options_for_select(@options, @value)}
    </select>
    <textarea
      :if={@type == "textarea"}
      id={@control_id}
      name={@name}
      class={["jidoka-input", @control_class]}
      disabled={@disabled}
      required={@required}
      aria-invalid={@errors != [] && "true"}
      aria-describedby={@described_by}
      {@rest}
    >{Phoenix.HTML.Form.normalize_value("textarea", @value)}</textarea>
    <input
      :if={@type == "checkbox"}
      type="hidden"
      name={@name}
      value="false"
      disabled={@disabled}
      form={@rest[:form]}
    />
    <input
      :if={@type not in ["select", "textarea"]}
      id={@control_id}
      type={@type}
      name={@name}
      value={control_value(@type, @value)}
      checked={checked?(@type, @checked, @value)}
      class={[
        if(@type in ["radio", "checkbox"], do: "jidoka-choice", else: "jidoka-input"),
        @control_class
      ]}
      disabled={@disabled}
      required={@required}
      aria-invalid={@errors != [] && "true"}
      aria-describedby={@described_by}
      {@rest}
    />
    """
  end

  @doc "Groups form fields that share a label."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(disabled form name))
  slot(:inner_block, required: true)

  def group(assigns) do
    ~H"""
    <fieldset class={["jidoka-fieldset", @class]} {@rest}>
      <legend>{@label}</legend>
      {render_slot(@inner_block)}
    </fieldset>
    """
  end

  defp described_by(assigns) do
    [
      assigns.description && "#{assigns.control_id}-help",
      assigns.errors != [] && "#{assigns.control_id}-errors",
      assigns[:counter] && "#{assigns.control_id}-count"
    ]
    |> Enum.filter(& &1)
    |> case do
      [] -> nil
      ids -> Enum.join(ids, " ")
    end
  end

  defp over_limit?(value, max) do
    case limit(max) do
      nil -> false
      limit -> value |> to_string() |> String.length() > limit
    end
  end

  defp count_text(value, max) do
    count = value |> to_string() |> String.length()

    case limit(max) do
      nil -> "#{count} characters"
      limit -> "#{count} of #{limit} characters"
    end
  end

  # A `maxlength` that is not a whole number gives no limit, as in the browser.
  defp limit(max) when is_integer(max) and max >= 0, do: max

  defp limit(max) when is_binary(max) do
    case Integer.parse(String.trim(max)) do
      {limit, ""} when limit >= 0 -> limit
      _other -> nil
    end
  end

  defp limit(_max), do: nil

  defp control_value("checkbox", _value), do: "true"
  defp control_value("file", _value), do: nil
  defp control_value(type, value), do: Phoenix.HTML.Form.normalize_value(type, value)

  defp checked?("checkbox", nil, value), do: Phoenix.HTML.Form.normalize_value("checkbox", value)
  defp checked?(_type, checked, _value), do: checked

  defp field_errors(field) do
    if Phoenix.Component.used_input?(field) do
      Enum.map(field.errors, fn
        {message, opts} ->
          case opts[:count] do
            nil ->
              Gettext.dgettext(Jidoka.UIWeb.Gettext, "errors", message, opts)

            count ->
              Gettext.dngettext(Jidoka.UIWeb.Gettext, "errors", message, message, count, opts)
          end

        message when is_binary(message) ->
          message
      end)
    else
      []
    end
  end
end
