defmodule Jidoka.UI.Chat do
  @moduledoc """
  Room, message, evidence, and composer components for conversational LiveViews.

  The host supplies message data and handles events, uploads, and permissions.
  Pass HEEx or sanitized rich content to slots.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Badge, Button, Content, Data, Feedback, Navigation}
  alias Jidoka.UI.Chelekom.{Card, Dialog, Menu, Pill, Popover, Separator, Textarea}

  @doc "Places a room header and composer around a scrollable conversation."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:header, required: true)
  slot(:inner_block, required: true)
  slot(:composer, required: true)

  @spec room(map()) :: Phoenix.LiveView.Rendered.t()
  def room(assigns) do
    ~H"""
    <section aria-label={@label} class={["jidoka-chat-room", @class]} {@rest}>
      {render_slot(@header)}
      {render_slot(@inner_block)}
      <div class="jidoka-chat-room__footer">{render_slot(@composer)}</div>
    </section>
    """
  end

  @doc "Displays the room identity and its controls. Set `title_level` to h1 when the room is the page subject."
  attr(:title, :string, required: true)
  attr(:title_level, :string, values: ~w(h1 h2 h3), default: "h2")
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:identity)
  slot(:actions)

  @spec room_header(map()) :: Phoenix.LiveView.Rendered.t()
  def room_header(assigns) do
    ~H"""
    <header class={["jidoka-chat-header", @class]} {@rest}>
      {render_slot(@identity)}
      <div class="jidoka-chat-header__title">
        <.dynamic_tag tag_name={@title_level}>{@title}</.dynamic_tag>
        <p :if={@description}>{@description}</p>
      </div>
      <div :if={@actions != []} class="jidoka-chat-actions">{render_slot(@actions)}</div>
    </header>
    """
  end

  @doc "Shows room members and optional room actions in an anchored popover."
  attr(:id, :string, required: true)
  attr(:title, :string, default: "In this room")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:trigger, required: true)
  slot(:actions)

  slot :person, required: true do
    attr(:name, :string, required: true)
    attr(:initials, :string, required: true)
    attr(:kind, :string, values: ~w(agent person))
    attr(:description, :string)
    attr(:presence, :string)
  end

  @spec participants(map()) :: Phoenix.LiveView.Rendered.t()
  def participants(assigns) do
    ~H"""
    <Popover.popover
      id={@id}
      align="end"
      class={@class}
      trigger_class="jidoka-button jidoka-chat-trigger"
      popup_class="jidoka-chat-popup jidoka-chat-participants"
      {@rest}
    >
      <:trigger>{render_slot(@trigger)}</:trigger>
      <:title>{@title}</:title>
      <div :if={@actions != []} class="jidoka-chat-actions">{render_slot(@actions)}</div>
      <ul class="jidoka-chat-people">
        <li :for={person <- @person}>
          <Data.avatar initials={person.initials} data-object={person[:kind]} />
          <div>
            <strong>{person.name}</strong><small :if={person[:description]}>{person.description}</small>
          </div>
          <small :if={person[:presence]} class="jidoka-chat-presence">{person.presence}</small>
        </li>
      </ul>
    </Popover.popover>
    """
  end

  @doc """
  Displays a chronological transcript. Use stable IDs on message rows so the
  viewport can preserve the reading position when the host prepends history.
  Put a LiveView stream container inside the default slot when needed.
  To show a new turn after an explicit send, push `"jidoka:chat:follow"`
  with a payload that contains this transcript's `id`.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: "Conversation messages")
  attr(:initial_position, :string, values: ~w(start end), default: "end")
  attr(:new_count, :integer, default: 0)

  attr(:on_jump, :any,
    default: nil,
    doc: "Runs when the user jumps to the latest messages. Sends no message data."
  )

  attr(:on_follow_change, :string, default: nil, doc: "LiveView event with a following boolean.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:history)
  slot(:inner_block, required: true)
  slot(:footer)

  @spec transcript(map()) :: Phoenix.LiveView.Rendered.t()
  def transcript(assigns) do
    ~H"""
    <div
      id={@id}
      class={["jidoka-chat-transcript", @class]}
      phx-hook="JidokaChatTranscript"
      data-initial-position={@initial_position}
      data-on-follow-change={@on_follow_change}
      {@rest}
    >
      <div data-chat-scroll class="jidoka-chat-scroll" role="region" aria-label={@label} tabindex="0">
        <div data-chat-content class="jidoka-chat-flow">
          <div :if={@history != []} class="jidoka-chat-history">{render_slot(@history)}</div>
          {render_slot(@inner_block)}
          {render_slot(@footer)}
        </div>
      </div>
      <Button.button
        :if={@new_count > 0}
        class="jidoka-chat-jump"
        variant="secondary"
        data-chat-jump
        phx-click={@on_jump}
      >
        <span aria-hidden="true">↓</span>
        {if @new_count == 1, do: "1 new message", else: "#{@new_count} new messages"}
      </Button.button>
    </div>
    """
  end

  @doc "Marks a date or the start of unread messages."
  attr(:label, :string, required: true)
  attr(:unread, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec divider(map()) :: Phoenix.LiveView.Rendered.t()
  def divider(assigns) do
    ~H"""
    <Separator.separator
      decorative
      class={["jidoka-chat-divider", @class]}
      data-unread={@unread}
      {@rest}
    >
      {@label}
    </Separator.separator>
    """
  end

  @doc "Shows an agent, participant, or outgoing message with optional controls and supporting content."
  attr(:id, :string, required: true)
  attr(:author, :string, required: true)
  attr(:role, :string, values: ~w(agent person self), default: "agent")
  attr(:initials, :string, default: nil)
  attr(:description, :string, default: nil)
  attr(:time, :string, default: nil)
  attr(:datetime, :string, default: nil)
  attr(:text, :string, default: nil, doc: "Plain message text. Line breaks are preserved.")
  attr(:state, :string, values: ~w(ready streaming edited failed), default: "ready")

  attr(:generated, :boolean,
    default: false,
    doc: "Shows an AI label next to the author. Put a provenance footer in `details`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:identity)
  slot(:receipt)
  slot(:actions)
  slot(:quote)
  slot(:inner_block)
  slot(:details)

  @spec message(map()) :: Phoenix.LiveView.Rendered.t()
  def message(assigns) do
    ~H"""
    <article
      id={@id}
      data-chat-message
      data-role={@role}
      data-state={@state}
      data-generated={@generated}
      class={["jidoka-chat-message", @class]}
      {@rest}
    >
      <div :if={@role != "self"} class="jidoka-chat-message__identity">
        <Data.avatar
          :if={@identity == []}
          initials={@initials || String.first(@author) || "?"}
          data-object={@role}
        />
        {render_slot(@identity)}
      </div>
      <div class="jidoka-chat-message__body">
        <header class="jidoka-chat-message__meta">
          <strong>{@author}</strong>
          <Jidoka.UI.Content.ai_label :if={@generated} />
          <small :if={@description} class="jidoka-chat-message__role">{@description}</small>
          <time :if={@time} datetime={@datetime}>{@time}</time>
          <small :if={@state == "edited"}>Edited</small>
          <small :if={@state == "streaming"}>Responding</small>
          {render_slot(@receipt)}
        </header>
        <div class="jidoka-chat-message__bubble">
          {render_slot(@quote)}
          <p :if={@text} class="jidoka-chat-message__text">{@text}</p>
          {render_slot(@inner_block)}
        </div>
        {render_slot(@details)}
      </div>
      <div :if={@actions != []} class="jidoka-chat-message__actions">{render_slot(@actions)}</div>
    </article>
    """
  end

  @doc "Displays an outgoing message receipt. Place a retry action next to the failed message."
  attr(:state, :string, values: ~w(sending sent delivered read failed), required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec receipt(map()) :: Phoenix.LiveView.Rendered.t()
  def receipt(assigns) do
    ~H"""
    <span class={["jidoka-chat-receipt", @class]} data-state={@state} {@rest}>
      {String.capitalize(@state)}
    </span>
    """
  end

  @doc "Announces an agent or room activity update. Use it for typing and response state."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec activity_status(map()) :: Phoenix.LiveView.Rendered.t()
  def activity_status(assigns) do
    ~H"""
    <div role="status" class={["jidoka-chat-activity", @class]} {@rest}>
      <span class="jidoka-chat-activity__dots" aria-hidden="true"><i></i><i></i><i></i></span>
      <span>{render_slot(@inner_block)}</span>
    </div>
    """
  end

  @doc "Places message or composer actions in a keyboard-operable Chelekom menu."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:side, :string, values: ~w(top right bottom left), default: "bottom")
  attr(:align, :string, values: ~w(start center end), default: "end")
  attr(:disabled, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:icon)

  slot :item do
    attr(:label, :string, required: true)
    attr(:click, :any, required: true)
    attr(:value, :string)
    attr(:disabled, :boolean)
    attr(:danger, :boolean)
  end

  slot :submenu do
    attr(:label, :string, required: true)
    attr(:items, :list, required: true, doc: "Maps with the same fields as the item slot.")
  end

  @spec action_menu(map()) :: Phoenix.LiveView.Rendered.t()
  def action_menu(assigns) do
    ~H"""
    <Menu.menu
      id={@id}
      side={@side}
      align={@align}
      disabled={@disabled}
      class={@class}
      trigger_class="jidoka-button jidoka-chat-trigger"
      popup_class="jidoka-chat-popup jidoka-chat-menu"
      {@rest}
    >
      <:trigger>
        <span :if={@icon != []} aria-hidden="true">{render_slot(@icon)}</span>
        <span class={@icon != [] && "jidoka-visually-hidden"}>{@label}</span>
      </:trigger>
      <.menu_action :for={item <- @item} item={item} />
      <Menu.menu_submenu
        :for={{submenu, index} <- Enum.with_index(@submenu)}
        id={"#{@id}-submenu-#{index}"}
        label={submenu.label}
        trigger_class="jidoka-chat-menu__item"
        popup_class="jidoka-chat-popup jidoka-chat-menu"
      >
        <.menu_action :for={item <- submenu.items} item={item} />
      </Menu.menu_submenu>
    </Menu.menu>
    """
  end

  attr(:item, :map, required: true)

  defp menu_action(assigns) do
    ~H"""
    <Menu.menu_item
      class="jidoka-chat-menu__item"
      disabled={@item[:disabled] || false}
      data-danger={@item[:danger]}
      phx-click={@item.click}
      phx-value-id={@item[:value]}
    >
      {@item.label}
    </Menu.menu_item>
    """
  end

  @doc "Shows reaction counts and the current participant's selection."
  attr(:label, :string, default: "Reactions")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:emoji, :string, required: true)
    attr(:label, :string, required: true)
    attr(:count, :integer, required: true)
    attr(:selected, :boolean)
    attr(:click, :any)
    attr(:value, :string)
  end

  @spec reactions(map()) :: Phoenix.LiveView.Rendered.t()
  def reactions(assigns) do
    ~H"""
    <ul class={["jidoka-chat-reactions", @class]} aria-label={@label} {@rest}>
      <li :for={item <- @item}>
        <Button.button
          :if={item[:click]}
          variant="quiet"
          aria-label={"#{item.label}, #{item.count}"}
          aria-pressed={to_string(item[:selected] == true)}
          phx-click={item.click}
          phx-value-id={item[:value]}
        ><span aria-hidden="true">{item.emoji}</span> {item.count}</Button.button>
        <span :if={!item[:click]} class="jidoka-chat-reaction">
          <span aria-hidden="true">{item.emoji}</span><span class="jidoka-visually-hidden">{item.label}</span> {item.count}
        </span>
      </li>
    </ul>
    """
  end

  @doc "Identifies a reply, quoted message, or draft being edited."
  attr(:label, :string, required: true)
  attr(:preview, :string, default: nil)
  attr(:href, :string, default: nil)
  attr(:on_cancel, :any, default: nil, doc: "Clears the reply target. Sends no reply data.")
  attr(:cancel_label, :string, default: "Cancel reply")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec reply_context(map()) :: Phoenix.LiveView.Rendered.t()
  def reply_context(assigns) do
    ~H"""
    <div class={["jidoka-chat-context", @class]} {@rest}>
      <div class="jidoka-chat-context__text">
        <Navigation.link :if={@href} href={@href}>{@label}</Navigation.link>
        <strong :if={!@href}>{@label}</strong>
        <p :if={@preview}>{@preview}</p>
      </div>
      <Button.button
        :if={@on_cancel}
        class="jidoka-chat-trigger"
        variant="quiet"
        phx-click={@on_cancel}
        aria-label={@cancel_label}
      >
        <span aria-hidden="true">×</span>
      </Button.button>
    </div>
    """
  end

  @doc "Shows a thread count as a native link, a host action or a static label."
  attr(:count, :integer, required: true)
  attr(:description, :string, default: nil)
  attr(:click, :any, default: nil)
  attr(:patch, :string, default: nil)
  attr(:href, :string, default: nil)
  attr(:empty_label, :string, default: "0 replies")
  attr(:value, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec thread_link(map()) :: Phoenix.LiveView.Rendered.t()
  def thread_link(assigns) do
    text =
      case assigns.count do
        0 -> assigns.empty_label
        1 -> "1 reply"
        count -> "#{count} replies"
      end

    assigns = assign(assigns, text: text, classes: ["jidoka-chat-thread-link", assigns.class])

    ~H"""
    <%= cond do %>
      <% @patch || @href -> %>
        <Navigation.link patch={@patch} href={@href} variant="quiet" class={@classes} {@rest}>
          {@text}<small :if={@description}> · {@description}</small>
        </Navigation.link>
      <% @click -> %>
        <Button.button
          variant="quiet"
          class={@classes}
          phx-click={@click}
          phx-value-id={@value}
          {@rest}
        >
          {@text}<small :if={@description}> · {@description}</small>
        </Button.button>
      <% true -> %>
        <span class={@classes} {@rest}>{@text}<small :if={@description}> · {@description}</small></span>
    <% end %>
    """
  end

  @doc "Shows a conversation thread, workspace, or attachment in a modal panel."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:side, :string, values: ~w(right center), default: "right")
  attr(:open, :boolean, default: false)

  attr(:on_open_change, :string,
    default: nil,
    doc: "Reports the panel state as a boolean `open` value."
  )

  attr(:target, :string, default: nil)
  attr(:final_focus, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:trigger)
  slot(:inner_block, required: true)

  @spec panel(map()) :: Phoenix.LiveView.Rendered.t()
  def panel(assigns) do
    ~H"""
    <Dialog.dialog
      id={@id}
      open={@open}
      on_open_change={@on_open_change}
      on_open_change_target={@target || "##{@id}"}
      final_focus={@final_focus}
      initial_focus={"##{@id}-close"}
      class={["jidoka-chat-panel", @class]}
      data-side={@side}
      trigger_class="jidoka-button"
      {@rest}
    >
      <:trigger :if={@trigger != []}>{render_slot(@trigger)}</:trigger>
      <:title>{@title}</:title>
      <:description :if={@description}>{@description}</:description>
      <Button.button
        id={@id <> "-close"}
        class="jidoka-chat-panel__close jidoka-chat-trigger"
        variant="quiet"
        data-close
        aria-label={"Close #{@title}"}
      >
        <span aria-hidden="true">×</span>
      </Button.button>
      {render_slot(@inner_block)}
    </Dialog.dialog>
    """
  end

  @doc "Adds the design system typography for formatted message content."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec rich_content(map()) :: Phoenix.LiveView.Rendered.t()
  def rich_content(assigns) do
    ~H"""
    <div class={["jidoka-chat-rich", @class]} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  @doc "Displays escaped source code, its language, and a copy control."
  attr(:id, :string, required: true)
  attr(:text, :string, required: true)
  attr(:language, :string, default: "Code")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec code_sample(map()) :: Phoenix.LiveView.Rendered.t()
  def code_sample(assigns) do
    ~H"""
    <div class={["jidoka-chat-code", @class]} {@rest}>
      <div class="jidoka-chat-code__header">
        <span>{@language}</span>
        <Content.copy_button id={@id <> "-copy"} text={@text} />
      </div>
      <Content.code_block text={@text} tabindex="0" />
    </div>
    """
  end

  @doc "Shows an attachment or a link preview with an optional image."
  attr(:title, :string, required: true)
  attr(:detail, :string, default: nil)
  attr(:kind, :string, values: ~w(file image link), default: "file")
  attr(:image, :string, default: nil)
  attr(:image_alt, :string, default: "")
  attr(:href, :string, default: nil)
  attr(:click, :any, default: nil)
  attr(:value, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec preview_card(map()) :: Phoenix.LiveView.Rendered.t()
  def preview_card(assigns) do
    ~H"""
    <div class={["jidoka-chat-preview", @class]} data-kind={@kind} {@rest}>
      <Navigation.link :if={@href} href={@href} class="jidoka-chat-preview__item"><.preview_media {assigns} /></Navigation.link>
      <Button.button
        :if={!@href && @click}
        variant="secondary"
        class="jidoka-chat-preview__item"
        phx-click={@click}
        phx-value-id={@value}
      >
        <.preview_media {assigns} />
      </Button.button>
      <div :if={!@href && !@click} class="jidoka-chat-preview__item">
        <.preview_media {assigns} />
      </div>
    </div>
    """
  end

  defp preview_media(assigns) do
    ~H"""
    <img :if={@image} src={@image} alt={@image_alt} loading="lazy" />
    <span :if={!@image} class="jidoka-chat-preview__mark" aria-hidden="true">
      {case @kind do
        "link" -> "↗"
        "image" -> "▧"
        "file" -> "▤"
      end}
    </span>
    <span><strong>{@title}</strong><small :if={@detail}>{@detail}</small></span>
    """
  end

  @doc "Discloses analysis, sources, or agent and tool work beneath a message."
  attr(:title, :string, required: true)
  attr(:summary, :string, default: nil)
  attr(:kind, :string, values: ~w(analysis sources activity), default: "analysis")
  attr(:open, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec disclosure(map()) :: Phoenix.LiveView.Rendered.t()
  def disclosure(assigns) do
    ~H"""
    <Navigation.disclosure
      open={@open}
      class={["jidoka-chat-disclosure", @class]}
      data-kind={@kind}
      {@rest}
    >
      <:summary><strong>{@title}</strong><small :if={@summary}>{@summary}</small></:summary>
      {render_slot(@inner_block)}
    </Navigation.disclosure>
    """
  end

  @doc "Lists agent or tool actions with explicit states."
  attr(:label, :string, default: "Agent activity")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :step, required: true do
    attr(:title, :string, required: true)
    attr(:detail, :string)

    attr(:state, :string,
      values: ~w(current ready running complete warning stale unknown incomplete failed)
    )

    attr(:status, :string)
  end

  @spec steps(map()) :: Phoenix.LiveView.Rendered.t()
  def steps(assigns) do
    ~H"""
    <ul class={["jidoka-chat-steps", @class]} aria-label={@label} {@rest}>
      <li :for={step <- @step}>
        <div><strong>{step.title}</strong><small :if={step[:detail]}>{step.detail}</small></div>
        <Feedback.status_indicator :if={step[:state]} state={step.state} label={step[:status]} />
        {if step[:inner_block], do: render_slot(step)}
      </li>
    </ul>
    """
  end

  @doc "Presents an agent result, permission request, or decision with host actions."
  attr(:title, :string, required: true)
  attr(:kind, :string, values: ~w(result permission decision), default: "result")
  attr(:status, :string, default: nil)
  attr(:tone, :string, values: ~w(neutral info success warning danger), default: "neutral")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)
  slot(:feedback)

  @spec request_card(map()) :: Phoenix.LiveView.Rendered.t()
  def request_card(assigns) do
    ~H"""
    <Card.card class={["jidoka-chat-request", @class]} data-kind={@kind} data-tone={@tone} {@rest}>
      <div class="jidoka-chat-request__heading">
        <strong>{@title}</strong>
        <Badge.badge :if={@status} tone={@tone}>{@status}</Badge.badge>
      </div>
      {render_slot(@inner_block)}
      <div :if={@actions != []} class="jidoka-chat-actions">{render_slot(@actions)}</div>
      <div :if={@feedback != []} role="status">{render_slot(@feedback)}</div>
    </Card.card>
    """
  end

  @doc """
  A question or read-only summary. Supply {label, value} pairs for facts and
  {label, id} pairs for options. Only an unanswered decision can send an event.
  The host authorizes the response and supplies the confirmed selection.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:message_id, :string, required: true)
  attr(:kind, :string, values: ~w(decision result), default: "decision")
  attr(:facts, :list, default: [])
  attr(:options, :list, default: [])
  attr(:can_respond, :boolean, default: false)
  attr(:on_response, :any, default: nil, doc: "Receives message and option IDs.")
  attr(:target, :any, default: nil)
  attr(:selected, :string, default: nil)
  attr(:pending, :boolean, default: false)
  attr(:error, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block)

  @spec choice_card(map()) :: Phoenix.LiveView.Rendered.t()
  def choice_card(assigns) do
    status =
      cond do
        assigns.kind == "result" -> nil
        assigns.selected -> "Answered"
        assigns.pending -> "Sending"
        true -> "Decision"
      end

    open = assigns.kind == "decision" and is_nil(assigns.selected)
    assigns = assign(assigns, status: status, open: open)

    ~H"""
    <.request_card
      id={@id}
      class={@class}
      title={@title}
      kind={@kind}
      status={@status}
      tone={if @open, do: "info", else: "neutral"}
      phx-hook="JidokaChatChoice"
      aria-busy={to_string(@pending)}
      {@rest}
    >
      {render_slot(@inner_block)}
      <Data.facts :if={@facts != []} data-request-facts>
        <:item :for={{label, value} <- @facts} label={label}>{value}</:item>
      </Data.facts>
      <:actions :if={@open && @can_respond && @on_response && @options != []}>
        <div role="group" aria-label="Reply options" class="jidoka-chat-actions">
          <Button.button
            :for={{label, id} <- @options}
            variant="secondary"
            disabled={@pending}
            phx-click={@on_response}
            phx-target={@target}
            phx-value-message={@message_id}
            phx-value-option={id}
          >
            {label}
          </Button.button>
        </div>
      </:actions>
      <:feedback :if={@selected || @error || @pending}>
        <span :if={@selected} id={@id <> "-selected"} class="jidoka-chat-selected" tabindex="-1">
          <Feedback.status_indicator state="complete" label="Selected" />
          <strong>{@selected}</strong>
        </span>
        <span :if={@pending && !@selected}>Sending reply…</span>
        <span :if={@error && !@selected} class="jidoka-field__errors">{@error}</span>
      </:feedback>
    </.request_card>
    """
  end

  @doc "Shows a queued follow-up and provides controls to edit, send, or remove it."
  attr(:message, :string, required: true)
  attr(:label, :string, default: "Queued after the current response")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions, required: true)

  @spec queue(map()) :: Phoenix.LiveView.Rendered.t()
  def queue(assigns) do
    ~H"""
    <div class={["jidoka-chat-queue", @class]} {@rest}>
      <div role="status" class="jidoka-chat-context__text">
        <small>{@label}</small>
        <p>{@message}</p>
      </div>
      <div class="jidoka-chat-actions">{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc "Shows the scope and selected sources for the next message. The host checks access before use."
  attr(:scope, :string, required: true)
  attr(:label, :string, default: "Context for the next message")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :source do
    attr(:label, :string, required: true)
    attr(:on_remove, :any)
  end

  @spec context_scope(map()) :: Phoenix.LiveView.Rendered.t()
  def context_scope(assigns) do
    ~H"""
    <div role="group" aria-label={@label} class={["jidoka-chat-context", @class]} {@rest}>
      <div class="jidoka-chat-context__text" role="status">
        <strong>{@scope}</strong>
        <p :if={@source == []}>No sources selected</p>
        <p :if={@source != []}>
          {length(@source)} {if length(@source) == 1, do: "source", else: "sources"} selected
        </p>
      </div>
      <.draft_items :if={@source != []} label="Selected sources">
        <:item :for={source <- @source} label={source.label} on_remove={source[:on_remove]} />
      </.draft_items>
    </div>
    """
  end

  @doc "Shows recovery actions next to an interrupted response. Render the partial text and original sources in the message."
  attr(:label, :string, default: "Response stopped")
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)

  @spec recovery(map()) :: Phoenix.LiveView.Rendered.t()
  def recovery(assigns) do
    ~H"""
    <div class={["jidoka-chat-context", "jidoka-chat-recovery", @class]} {@rest}>
      <div class="jidoka-chat-context__text" role="status">
        <Feedback.status_indicator state="warning" label={@label} />
        <p :if={@description}>{@description}</p>
      </div>
      <div :if={@actions != []} class="jidoka-chat-actions">{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc "Shows selected files, images, or mentions and optional remove controls."
  attr(:label, :string, default: "Draft additions")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:label, :string, required: true)
    attr(:on_remove, :any)
    attr(:disabled, :boolean)
  end

  @spec draft_items(map()) :: Phoenix.LiveView.Rendered.t()
  def draft_items(assigns) do
    ~H"""
    <ul class={["jidoka-chat-draft", @class]} aria-label={@label} {@rest}>
      <li :for={item <- @item}>
        <Pill.pill
          with_remove={item[:on_remove] != nil}
          on_remove={item[:on_remove]}
          disabled={item[:disabled] || false}
          remove_label={"Remove #{item.label}"}
        >
          {item.label}
        </Pill.pill>
      </li>
    </ul>
    """
  end

  @doc """
  Places a growing message field and controls inside a host form.
  Mark the submit button with `data-chat-send` to enable Enter to send.
  Shift+Enter inserts a newline. Set
  enter_to_send to false for applications that use the native textarea keys.
  Cmd+Enter or Ctrl+Enter always sends.

  ## Rich editing

  Set `rich` to replace the textarea with an editing surface. The surface
  supports bold and italic text and writes Markdown to the host field, so the
  form submits Markdown. The textarea stays in the form as the field and as the
  fallback when JavaScript is unavailable. The editor ignores server updates
  to the field. To change the draft, push `jidoka:chat:draft` with the
  composer `id` and `text`. The text replaces the draft only when the draft is
  empty or still holds the last pushed text, unless `replace` is true. A new
  composer `id` also starts a new draft.

  `describedby` names an element that describes the field. The rich surface
  follows changes to it.

  `suggestions` opens a list when a trigger character starts a word. Each
  group is a map with `trigger`, `title`, and `items`, and an optional
  `field`. Each item has a `label` and can set `value`, `description`,
  `aliases`, `insert`, and `control`. Choosing an item replaces the typed
  token with `insert` (default empty), sets the group's form `field` to
  `value`, and clicks the element in the composer that matches `control`.
  Items with a `control` show only while that control is visible and enabled.

  `dictation` adds a microphone control. Pass `provider`, `model`,
  `duration_ms`, `max_bytes`, and `upload` (the LiveView upload name; render
  its `live_file_input` in the same LiveView). Optional keys are `draft`,
  `begin` (default `"begin-dictation"`), and `cancel` (default
  `"cancel-dictation"`). The hook asks for consent once per provider, records
  audio, and pushes `begin` with `id`, `model`, `draft`, and `duration`. A
  reply of `%{accepted: true}` uploads the recording. Push
  `jidoka:chat:dictation` with `id`, `draft`, and `text` or `error` to finish.
  """
  attr(:id, :string, required: true)
  attr(:field, Phoenix.HTML.FormField, required: true)
  attr(:label, :string, default: "Message")
  attr(:placeholder, :string, default: nil)
  attr(:disabled, :boolean, default: false)
  attr(:enter_to_send, :boolean, default: true)

  attr(:describedby, :string,
    default: nil,
    doc: "ID of an element that describes the message field."
  )

  attr(:rich, :boolean, default: false, doc: "Use the Markdown editing surface.")
  attr(:suggestions, :list, default: [], doc: "Suggestion groups for the rich surface.")
  attr(:dictation, :map, default: nil, doc: "Dictation settings for the rich surface.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:context)
  slot(:attachments)
  slot(:tools)
  slot(:actions, required: true)

  @spec composer(map()) :: Phoenix.LiveView.Rendered.t()
  def composer(assigns) do
    assigns = assign(assigns, :rich_on, assigns.rich and not assigns.disabled)

    ~H"""
    <div
      id={@id}
      class={["jidoka-chat-composer", @class]}
      phx-hook="JidokaChatComposer"
      data-enter-to-send={to_string(@enter_to_send)}
      data-rich={@rich_on && "true"}
      {@rest}
    >
      {render_slot(@context)}
      <div class="jidoka-chat-composer__input">
        <div :if={@attachments != []} class="jidoka-chat-composer__attachments">
          {render_slot(@attachments)}
        </div>
        {render_slot(@tools)}
        <%= if @rich_on do %>
          <.rich_field
            id={@id}
            field={@field}
            label={@label}
            placeholder={@placeholder || @label}
            describedby={@describedby}
          />
        <% else %>
          <label for={@field.id} class="jidoka-visually-hidden">{@label}</label>
          <Textarea.textarea
            field={@field}
            placeholder={@placeholder || @label}
            disabled={@disabled}
            min_rows={1}
            max_rows={6}
            autosize
            describedby={@describedby}
          />
        <% end %>
        <.dictation_controls :if={@rich_on && @dictation} id={@id} dictation={@dictation} />
        <div class="jidoka-chat-actions">{render_slot(@actions)}</div>
      </div>
      <.suggestion_list :if={@rich_on && @suggestions != []} id={@id} groups={@suggestions} />
      <div
        :if={@rich_on && @dictation}
        id={"#{@id}-dictation-notice"}
        class="jidoka-chat-dictation-notice"
        phx-update="ignore"
        data-dictation-notice
        hidden
      >
        <p data-dictation-message role="status"></p>
        <Button.button variant="primary" data-dictation-confirm hidden>Record</Button.button>
        <Button.button data-dictation-retry hidden>Retry</Button.button>
        <Button.button variant="quiet" data-dictation-discard>Dismiss</Button.button>
      </div>
    </div>
    """
  end

  attr(:id, :string, required: true)
  attr(:field, Phoenix.HTML.FormField, required: true)
  attr(:label, :string, required: true)
  attr(:placeholder, :string, required: true)
  attr(:describedby, :string, default: nil)

  defp rich_field(assigns) do
    ~H"""
    <div
      id={"#{@id}-editor"}
      class="jidoka-chat-editor"
      phx-update="ignore"
      data-chat-editor-root
      data-describedby={@describedby}
    >
      <div data-chat-editor-fallback>
        <label for={@field.id} class="jidoka-visually-hidden">{@label}</label>
        <textarea
          id={@field.id}
          name={@field.name}
          placeholder={@placeholder}
          rows="2"
          aria-describedby={@describedby}
          data-chat-field
        >{Phoenix.HTML.Form.normalize_value("textarea", @field.value)}</textarea>
      </div>
      <div
        id={"#{@id}-surface"}
        class="jidoka-chat-editor__surface"
        contenteditable="true"
        role="textbox"
        aria-multiline="true"
        aria-label={@label}
        aria-describedby={@describedby}
        data-placeholder={@placeholder}
        data-chat-surface
        hidden
      ></div>
      <div
        id={"#{@id}-format"}
        class="jidoka-chat-editor__format"
        role="toolbar"
        aria-label="Text formatting"
        data-chat-format
        hidden
      >
        <button type="button" data-chat-format-command="bold" aria-label="Bold" title="Bold">
          <strong aria-hidden="true">B</strong>
        </button>
        <button type="button" data-chat-format-command="italic" aria-label="Italic" title="Italic">
          <em aria-hidden="true">I</em>
        </button>
      </div>
    </div>
    """
  end

  attr(:id, :string, required: true)
  attr(:groups, :list, required: true)

  defp suggestion_list(assigns) do
    ~H"""
    <div
      id={"#{@id}-suggestions"}
      class="jidoka-chat-popup jidoka-chat-suggestions"
      role="listbox"
      aria-label="Suggestions"
      data-chat-suggestions
      hidden
    >
      <div
        :for={{group, group_index} <- Enum.with_index(@groups)}
        role="group"
        aria-labelledby={"#{@id}-suggestions-#{group_index}-title"}
        data-suggestion-group={group.trigger}
        data-suggestion-field={group[:field]}
        hidden
      >
        <p id={"#{@id}-suggestions-#{group_index}-title"} class="jidoka-chat-suggestions__title">
          {group.title}
        </p>
        <div
          :for={{item, index} <- Enum.with_index(group.items)}
          id={"#{@id}-suggestion-#{group_index}-#{index}"}
          role="option"
          aria-selected="false"
          class="jidoka-chat-menu__item"
          data-suggestion-match={suggestion_match(item)}
          data-suggestion-insert={item[:insert] || ""}
          data-suggestion-value={item[:value]}
          data-suggestion-control={item[:control]}
        >
          <strong>{item.label}</strong>
          <span :if={item[:description]}>{item.description}</span>
        </div>
      </div>
    </div>
    """
  end

  defp suggestion_match(item) do
    [item.label | List.wrap(item[:aliases])]
    |> Enum.map_join(" ", &String.downcase(to_string(&1)))
  end

  attr(:id, :string, required: true)
  attr(:dictation, :map, required: true)

  defp dictation_controls(assigns) do
    ~H"""
    <Button.button
      id={"#{@id}-dictation"}
      variant="quiet"
      class="jidoka-chat-dictation__mic"
      aria-label="Start dictation"
      title="Start dictation"
      data-dictation-mic
      data-provider={@dictation.provider}
      data-model={@dictation.model}
      data-duration-ms={@dictation.duration_ms}
      data-max-bytes={@dictation.max_bytes}
      data-upload={@dictation.upload}
      data-draft={@dictation[:draft]}
      data-begin-event={@dictation[:begin] || "begin-dictation"}
      data-cancel-event={@dictation[:cancel] || "cancel-dictation"}
    >
      <.dictation_icon name="microphone" />
    </Button.button>
    <div
      id={"#{@id}-dictation-controls"}
      class="jidoka-chat-dictation"
      phx-update="ignore"
      data-dictation-controls
      hidden
    >
      <button
        type="button"
        class="jidoka-chat-dictation__button"
        aria-label="Cancel recording"
        title="Cancel"
        data-dictation-cancel
      >
        <.dictation_icon name="close" />
      </button>
      <canvas
        class="jidoka-chat-dictation__meter"
        width="480"
        height="28"
        aria-hidden="true"
        data-dictation-meter
        hidden
      ></canvas>
      <span class="jidoka-chat-dictation__time" aria-hidden="true" data-dictation-time hidden>
        0:00
      </span>
      <span class="jidoka-chat-dictation__status" role="status" data-dictation-status></span>
      <button
        type="button"
        class="jidoka-chat-dictation__button"
        aria-label="Stop recording"
        title="Stop recording"
        data-dictation-stop
        hidden
      >
        <.dictation_icon name="stop" />
      </button>
    </div>
    """
  end

  attr(:name, :string, required: true)

  defp dictation_icon(%{name: "microphone"} = assigns) do
    ~H"""
    <svg
      viewBox="0 0 20 20"
      width="18"
      height="18"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      stroke-width="1.6"
      stroke-linecap="round"
    >
      <rect x="7" y="2.5" width="6" height="10" rx="3" />
      <path d="M4.5 9.5a5.5 5.5 0 0 0 11 0M10 15v2.5" />
    </svg>
    """
  end

  defp dictation_icon(%{name: "stop"} = assigns) do
    ~H"""
    <svg viewBox="0 0 20 20" width="16" height="16" aria-hidden="true" fill="currentColor">
      <rect x="5" y="5" width="10" height="10" rx="1.5" />
    </svg>
    """
  end

  defp dictation_icon(%{name: "close"} = assigns) do
    ~H"""
    <svg
      viewBox="0 0 20 20"
      width="16"
      height="16"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      stroke-width="1.8"
      stroke-linecap="round"
    >
      <path d="M5 5l10 10M15 5L5 15" />
    </svg>
    """
  end
end
