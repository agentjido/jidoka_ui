defmodule Jidoka.UI.Content do
  @moduledoc "Copyable text, attachments, conversation messages, and citations."
  use Phoenix.Component

  @doc "Marks a keyboard key or shortcut. Use one key element per key if needed."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec kbd(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec local_time(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec copy_button(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec code_block(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec file_input(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec attachments(map()) :: Phoenix.LiveView.Rendered.t()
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

  @doc """
  Links a claim to a source with contextual link text.

  Set `index` to show a source number that matches a sources list.
  """
  attr(:href, :string, required: true)
  attr(:index, :integer, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec citation(map()) :: Phoenix.LiveView.Rendered.t()
  def citation(assigns) do
    ~H"""
    <Navigation.link
      href={@href}
      class={["jidoka-citation", @class]}
      data-object="evidence"
      data-index={@index}
      {@rest}
    >{render_slot(@inner_block)}</Navigation.link>
    """
  end

  @doc """
  Marks content that an agent wrote. Keep it next to the author or the field
  until a person reviews the content.
  """
  attr(:label, :string, default: "AI")
  attr(:description, :string, default: "Written by an agent")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec ai_label(map()) :: Phoenix.LiveView.Rendered.t()
  def ai_label(assigns) do
    ~H"""
    <span class={["jidoka-ai-label", @class]} title={@description} {@rest}>
      {@label}<span class="jidoka-visually-hidden">: {@description}</span>
    </span>
    """
  end

  @doc """
  Shows the review state of agent-made content and how the agent made it.

  Each `fact` names one input, such as the inference profile, the tools, the
  sources, or the run time. The host supplies the review action in `actions`.
  """
  attr(:reviewed_by, :string, default: nil, doc: "Name of the reviewer. Nil means not reviewed.")
  attr(:summary, :string, default: "How this was made")
  attr(:open, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :fact do
    attr(:label, :string, required: true)
  end

  slot(:actions)

  @spec provenance(map()) :: Phoenix.LiveView.Rendered.t()
  def provenance(assigns) do
    ~H"""
    <footer class={["jidoka-provenance", @class]} {@rest}>
      <Jidoka.UI.Badge.badge tone={if @reviewed_by, do: "success", else: "warning"}>
        {if @reviewed_by, do: "Reviewed by #{@reviewed_by}", else: "Not reviewed"}
      </Jidoka.UI.Badge.badge>
      <details :if={@fact != []} class="jidoka-provenance__details" open={@open}>
        <summary>{@summary}</summary>
        <dl class="jidoka-facts">
          <div :for={fact <- @fact}>
            <dt>{fact.label}</dt>
            <dd>{render_slot(fact)}</dd>
          </div>
        </dl>
      </details>
      <div :if={@actions != []} class="jidoka-provenance__actions">{render_slot(@actions)}</div>
    </footer>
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

  @spec message(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec composer(map()) :: Phoenix.LiveView.Rendered.t()
  def composer(assigns) do
    ~H"""
    <div class={["jidoka-composer", @class]} {@rest}>
      <Field.input field={@field} type="textarea" label={@label} disabled={@disabled} rows="3" />
      <div class="jidoka-actions">{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc """
  Renders code with line numbers, highlighted lines, an optional diff view,
  a wrap control, and a copy button.

  In a diff, lines that start with `+` or `-` are marked as added or removed
  in text, not only in color. `highlight` takes line numbers. `on_wrap`
  receives `wrap` as `"true"` or `"false"`; without it, the wrap state is fixed.
  """
  attr(:id, :string, required: true)
  attr(:code, :string, required: true)
  attr(:label, :string, required: true, doc: "Names the code region, such as a file name.")
  attr(:language, :string, default: nil)
  attr(:start, :integer, default: 1)
  attr(:highlight, :list, default: [])
  attr(:diff, :boolean, default: false)
  attr(:wrap, :boolean, default: false)

  attr(:on_wrap, :string,
    default: nil,
    doc: "Sends the next `wrap` setting as true or false text."
  )

  attr(:copy, :boolean, default: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec code_view(map()) :: Phoenix.LiveView.Rendered.t()
  def code_view(assigns) do
    assigns = assign(assigns, :lines, code_lines(assigns))

    ~H"""
    <figure
      id={@id}
      class={["jidoka-code-view", @class]}
      data-wrap={to_string(@wrap)}
      data-diff={@diff && "true"}
      {@rest}
    >
      <figcaption class="jidoka-code-view__bar">
        <span class="jidoka-code-view__label">{@label}</span>
        <span :if={@language} class="jidoka-caption">{@language}</span>
        <button
          :if={@on_wrap}
          type="button"
          class="jidoka-button"
          data-variant="quiet"
          aria-pressed={to_string(@wrap)}
          phx-click={@on_wrap}
          phx-value-wrap={to_string(!@wrap)}
        >
          Wrap lines
        </button>
        <.copy_button :if={@copy} id={@id <> "-copy"} text={@code} />
      </figcaption>
      <div class="jidoka-code-view__scroll" tabindex="0" role="region" aria-label={@label}>
        <table class="jidoka-code-view__table">
          <tbody>
            <tr
              :for={line <- @lines}
              data-change={line.change}
              data-highlight={line.highlight && "true"}
            >
              <td class="jidoka-code-view__number" aria-hidden="true">{line.number}</td>
              <td class="jidoka-code-view__line">
                <span :if={line.change} class="jidoka-visually-hidden">
                  {if line.change == "added", do: "Added: ", else: "Removed: "}
                </span>
                <span :if={line.highlight} class="jidoka-visually-hidden">Highlighted: </span>
                <code>{line.text}</code>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </figure>
    """
  end

  defp code_lines(%{code: code, start: start, highlight: highlight, diff: diff}) do
    code
    |> String.split("\n")
    |> Enum.with_index(start)
    |> Enum.map(fn {text, number} ->
      %{
        number: number,
        text: text,
        highlight: number in highlight,
        change: diff && line_change(text)
      }
    end)
  end

  defp line_change("+" <> _), do: "added"
  defp line_change("-" <> _), do: "removed"
  defp line_change(_), do: nil
end
