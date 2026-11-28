defmodule Jidoka.UI.Content do
  @moduledoc "Copyable text, attachments, conversation messages, and citations."
  use Phoenix.Component

  @doc "Marks a keyboard key or shortcut. Use one key element per key if needed."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def kbd(assigns) do
    ~H"""
    <kbd class={["jidoka-kbd", @class]} {@rest}>{render_slot(@inner_block)}</kbd>
    """
  end

  @doc "Renders a timestamp with a UTC fallback. The hook can format it in the viewer's timezone."
  attr(:id, :string, required: true)
  attr(:value, DateTime, required: true)
  attr(:format, :string, values: ~w(date time date-time), default: "date-time")
  attr(:show_zone, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def local_time(assigns) do
    assigns = assign(assigns, :utc, DateTime.shift_zone!(assigns.value, "Etc/UTC"))

    ~H"""
    <time
      id={@id}
      datetime={DateTime.to_iso8601(@utc)}
      phx-hook="JidokaLocalTime"
      data-format={@format}
      data-show-zone={to_string(@show_zone)}
      class={["jidoka-local-time", @class]}
      {@rest}
    >
      {Calendar.strftime(@utc, time_fallback_format(@format))}
    </time>
    """
  end

  defp time_fallback_format("date"), do: "%Y-%m-%d UTC"
  defp time_fallback_format("time"), do: "%H:%M UTC"
  defp time_fallback_format("date-time"), do: "%Y-%m-%d %H:%M UTC"

  alias Jidoka.UI.{Button, Field, Navigation}
  alias Jidoka.UI.Chelekom.{Code, FileInput}

  @doc "Copies caller-supplied text or a field's current value and announces the result."
  attr(:id, :string, required: true)
  attr(:text, :string, required: true)
  attr(:input, :string, default: nil, doc: "Optional ID of a text field to read before copying.")
  attr(:label, :string, default: "Copy")
  attr(:success, :string, default: "Copied.")
  attr(:failure, :string, default: "Could not copy. Select and copy the text.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def copy_button(assigns) do
    ~H"""
    <span
      id={@id}
      class={["jidoka-copy", @class]}
      phx-hook="JidokaCopy"
      data-text={@text}
      data-input={@input}
      data-success={@success}
      data-failure={@failure}
      {@rest}
    >
      <Button.button variant="secondary" data-copy-button aria-controls={@input}>{@label}</Button.button>
      <span role="status" data-copy-status phx-update="ignore" id={@id <> "-status"}></span>
    </span>
    """
  end

  @doc "Renders escaped code or log text with horizontal scrolling."
  attr(:text, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  def code_block(assigns) do
    ~H"""
    <Code.code block class={["jidoka-code", @class]} {@rest}>{@text}</Code.code>
    """
  end

  @doc "Renders a native file picker or the input for a host LiveView upload."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:name, :string, default: nil)
  attr(:upload, :any, default: nil)
  attr(:accept, :string, default: nil)
  attr(:multiple, :boolean, default: false)
  attr(:description, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(capture form))

  def file_input(assigns) do
    control_id = if assigns.upload, do: assigns.upload.ref, else: assigns.id

    descriptions =
      [
        assigns.description && "#{assigns.id}-help",
        assigns.errors != [] && "#{assigns.id}-errors"
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns = assign(assigns, control_id: control_id, descriptions: descriptions)

    ~H"""
    <div class={["jidoka-field", @class]}>
      <label for={@control_id}>{@label}</label>
      <.live_file_input
        :if={@upload}
        upload={@upload}
        disabled={@disabled}
        aria-invalid={@errors != [] && "true"}
        aria-describedby={if @descriptions != "", do: @descriptions}
        class="jidoka-input"
        {@rest}
      />
      <FileInput.file_input
        :if={!@upload}
        id={@control_id}
        name={@name}
        accept={@accept}
        multiple={@multiple}
        errors={@errors}
        disabled={@disabled}
        class="jidoka-input"
        describedby={if @descriptions != "", do: @descriptions}
        {@rest}
      />
      <p :if={@description} class="jidoka-field__help" id={@id <> "-help"}>{@description}</p>
      <ul :if={@errors != []} class="jidoka-field__errors" id={@id <> "-errors"}>
        <li :for={error <- @errors}>{error}</li>
      </ul>
    </div>
    """
  end

  @doc "Lists attached files with an optional link, size or state, and action."
  attr(:label, :string, default: "Attachments")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:name, :string, required: true)
    attr(:href, :string)
    attr(:detail, :string)
  end

  def attachments(assigns) do
    ~H"""
    <ul aria-label={@label} class={["jidoka-attachments", @class]} {@rest}>
      <li :for={item <- @item} data-object="artifact">
        <div>
          <Navigation.link :if={item[:href]} href={item.href}>{item.name}</Navigation.link>
          <strong :if={!item[:href]}>{item.name}</strong>
          <span :if={item[:detail]}>{item.detail}</span>
        </div>
        {if item[:inner_block], do: render_slot(item)}
      </li>
    </ul>
    """
  end

  @doc "Links a claim to a source with contextual link text."
  attr(:href, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def citation(assigns) do
    ~H"""
    <Navigation.link
      href={@href}
      class={["jidoka-citation", @class]}
      data-object="evidence"
      {@rest}
    >{render_slot(@inner_block)}</Navigation.link>
    """
  end

  @doc "Displays a message with optional citations and attachments."
  attr(:author, :string, required: true)
  attr(:time, :string, default: nil)
  attr(:datetime, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:sources)
  slot(:attachments)

  def message(assigns) do
    ~H"""
    <article class={["jidoka-message", @class]} data-object="thread" {@rest}>
      <header class="jidoka-toolbar">
        <strong>{@author}</strong>
        <time :if={@time} datetime={@datetime}>{@time}</time>
      </header>
      <div>{render_slot(@inner_block)}</div>
      <footer :if={@sources != [] or @attachments != []} class="jidoka-stack">
        {render_slot(@sources)}
        {render_slot(@attachments)}
      </footer>
    </article>
    """
  end

  @doc "Places the message field and actions inside a host form."
  attr(:field, Phoenix.HTML.FormField, required: true)
  attr(:label, :string, default: "Message")
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions, required: true)

  def composer(assigns) do
    ~H"""
    <div class={["jidoka-composer", @class]} {@rest}>
      <Field.input field={@field} type="textarea" label={@label} disabled={@disabled} rows="3" />
      <div class="jidoka-actions">{render_slot(@actions)}</div>
    </div>
    """
  end
end
