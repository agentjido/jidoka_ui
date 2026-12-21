defmodule Jidoka.UI.Feedback do
  @moduledoc "Alerts, empty states, and task progress."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.{Alert, EmptyState, Progress, Toast}
  alias Jidoka.UI.Layout

  @doc "Shows a placeholder shape. Put aria-busy on the loading region and keep its accessible name."
  attr(:shape, :string,
    values: ~w(text block circle row avatar card message table),
    default: "text",
    doc: "Match the component that loads: row, avatar, card, message, or table."
  )

  attr(:delay, :boolean,
    default: false,
    doc: "Wait `--jidoka-skeleton-delay` (300ms) before showing, so fast loads do not flash."
  )

  attr(:lines, :integer, default: 1, doc: "Line count for the text, card, and message shapes.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec skeleton(map()) :: Phoenix.LiveView.Rendered.t()
  def skeleton(assigns) do
    ~H"""
    <span
      class={["jidoka-skeleton", @class]}
      data-shape={@shape}
      data-delay={@delay && "true"}
      style={@lines > 1 && "--jidoka-skeleton-lines: #{@lines}"}
      aria-hidden="true"
      {@rest}
    ></span>
    """
  end

  @doc """
  Holds toasts. Toasts stack up to `limit`, pause on hover and focus, and close
  after `duration` ms. Use `urgency="assertive"` only for errors that block work.
  Each `<:toast>` can have one action button.
  """
  attr(:id, :string, required: true)
  attr(:limit, :integer, default: 3)

  attr(:duration, :integer,
    default: 6000,
    doc: "Use 0 for a toast with an action that must stay."
  )

  attr(:urgency, :string, values: ~w(polite assertive), default: "polite")
  attr(:close_label, :string, default: "Dismiss")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :toast do
    attr(:tone, :string)
    attr(:title, :string)
    attr(:action, :string, doc: "Action button text.")
    attr(:on_action, :string, doc: "Event for the action button.")
    attr(:value, :string, doc: "Sent as `phx-value-id` with the action.")
    attr(:duration, :integer)
  end

  @spec toast_region(map()) :: Phoenix.LiveView.Rendered.t()
  def toast_region(assigns) do
    ~H"""
    <Toast.toast
      id={@id}
      limit={@limit}
      duration={@duration}
      politeness={@urgency}
      close_label={@close_label}
      class={["jidoka-toast", @class]}
      toast_class="jidoka-toast__item"
      close_class="jidoka-toast__close"
      {@rest}
    >
      <:toast :for={toast <- @toast} duration={toast[:duration] || @duration}>
        <div class="jidoka-toast__body" data-tone={toast[:tone] || "neutral"}>
          <strong :if={toast[:title]}>{toast.title}</strong>
          <span>{render_slot(toast)}</span>
          <button
            :if={toast[:action]}
            type="button"
            class="jidoka-button"
            data-variant="secondary"
            phx-click={toast[:on_action]}
            phx-value-id={toast[:value]}
          >
            {toast.action}
          </button>
        </div>
      </:toast>
    </Toast.toast>
    """
  end

  @doc """
  Loads more items in a list or stream. `direction="newer"` sits at the top of a
  stream and states how many new items wait, so the view does not jump.
  """
  attr(:id, :string, required: true)
  attr(:on_load, :string, required: true, doc: "Requests more items in the supplied `direction`.")
  attr(:direction, :string, values: ~w(older newer), default: "older")
  attr(:count, :integer, default: nil, doc: "Items that wait. Newer only.")
  attr(:loading, :boolean, default: false)
  attr(:done, :boolean, default: false, doc: "No more items exist.")
  attr(:noun, :string, default: "items")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec load_more(map()) :: Phoenix.LiveView.Rendered.t()
  def load_more(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-load-more", @class]} data-direction={@direction} {@rest}>
      <p :if={@done} class="jidoka-caption">No more {@noun}.</p>
      <button
        :if={!@done}
        type="button"
        class="jidoka-button"
        data-variant={if @direction == "newer", do: "primary", else: "secondary"}
        phx-click={@on_load}
        phx-value-direction={@direction}
        disabled={@loading}
        aria-busy={@loading && "true"}
      >
        {load_more_label(@direction, @count, @noun, @loading)}
      </button>
      <span role="status" class="jidoka-visually-hidden">
        {if @loading, do: "Loading #{@noun}"}
      </span>
    </div>
    """
  end

  defp load_more_label(_direction, _count, noun, true), do: "Loading #{noun}…"

  defp load_more_label("newer", count, noun, _) when is_integer(count),
    do: "Show #{count} newer #{noun}"

  defp load_more_label("newer", _count, noun, _), do: "Show newer #{noun}"
  defp load_more_label(_direction, _count, noun, _), do: "Load more #{noun}"

  @doc "Shows a compact busy indicator with a visible label."
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec inline_loading(map()) :: Phoenix.LiveView.Rendered.t()
  def inline_loading(assigns) do
    ~H"""
    <span class={["jidoka-inline-loading", @class]} role="status" {@rest}>
      <span class="jidoka-button__spinner" aria-hidden="true"></span>
      {@label}
    </span>
    """
  end

  @doc "Shows an inline notice or a dismissible flash message."
  attr(:id, :string, required: true)
  attr(:title, :string, default: nil)
  attr(:tone, :string, values: ~w(neutral info success warning danger), default: "info")
  attr(:urgency, :string, values: ~w(polite assertive off), default: "off")
  attr(:dismissible, :boolean, default: false)

  attr(:on_dismiss, :any,
    default: nil,
    doc: "Runs a JS command or sends a LiveView event instead of hiding the alert locally."
  )

  attr(:close_label, :string, default: "Dismiss")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)
  slot(:inner_block, required: true)

  @spec alert(map()) :: Phoenix.LiveView.Rendered.t()
  def alert(assigns) do
    ~H"""
    <Alert.alert
      id={@id}
      urgency={@urgency}
      dismissible={@dismissible}
      on_dismiss={@on_dismiss}
      close_label={@close_label}
      class={["jidoka-alert", @class]}
      data-tone={@tone}
      {@rest}
    >
      <:title :if={@title}>{@title}</:title>
      <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
      {render_slot(@inner_block)}
    </Alert.alert>
    """
  end

  @doc """
  Explains why a collection is empty and gives a next step.

  For a first-run state, name the event that fills the collection. For a
  filtered state, name the filters and how many items they hide. Put one
  primary action and, when useful, one link to learn more in `actions`.
  The `visual` slot takes a decorative icon. The panel variant shows it.
  """
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:variant, :string, values: ~w(panel inline), default: "panel")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:visual)
  slot(:actions)

  @spec empty_state(map()) :: Phoenix.LiveView.Rendered.t()
  def empty_state(assigns) do
    ~H"""
    <EmptyState.empty_state
      title={@title}
      description={@description}
      class={["jidoka-empty-state", @class]}
      data-variant={@variant}
      {@rest}
    >
      <:indicator :if={@visual != [] && @variant == "panel"}>{render_slot(@visual)}</:indicator>
      <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
    </EmptyState.empty_state>
    """
  end

  @doc "Shows measured or indeterminate task progress."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, :integer, default: nil)
  attr(:max, :integer, default: 100)
  attr(:value_text, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec progress(map()) :: Phoenix.LiveView.Rendered.t()
  def progress(assigns) do
    ~H"""
    <Progress.progress
      id={@id}
      label={@label}
      value={@value}
      max={@max}
      value_text={@value_text}
      show_value={@value != nil}
      class={["jidoka-progress", @class]}
      {@rest}
    />
    """
  end

  @doc "Shows an explicit operational state with a label and a color cue."
  attr(:state, :string,
    values: ~w(current ready running complete warning stale unknown incomplete failed),
    required: true
  )

  attr(:label, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec status_indicator(map()) :: Phoenix.LiveView.Rendered.t()
  def status_indicator(assigns) do
    ~H"""
    <span class={["jidoka-status", @class]} data-state={@state} {@rest}>
      <span class="jidoka-status__dot" aria-hidden="true"></span>
      {@label || String.capitalize(@state)}
    </span>
    """
  end

  @doc "Shows the state of a service with optional diagnostic facts and host actions."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)

  attr(:state, :string,
    values: ~w(current ready running complete warning stale unknown incomplete failed),
    required: true
  )

  attr(:status, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:details)
  slot(:actions)

  @spec diagnostic_card(map()) :: Phoenix.LiveView.Rendered.t()
  def diagnostic_card(assigns) do
    ~H"""
    <Layout.panel id={@id} title={@title} class={@class} {@rest}>
      <div class="jidoka-stack">
        <div role="status" aria-atomic="true">
          <.status_indicator state={@state} label={@status} />
        </div>
        <p :if={@description}>{@description}</p>
        {render_slot(@details)}
        <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
      </div>
    </Layout.panel>
    """
  end

  @doc "Keeps feedback in the work area during loading, empty, error, and ready states."
  attr(:id, :string, required: true)
  attr(:state, :string, values: ~w(loading empty error ready), required: true)
  attr(:title, :string, default: nil)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block)
  slot(:actions)

  @spec workspace_state(map()) :: Phoenix.LiveView.Rendered.t()
  def workspace_state(assigns) do
    default_title =
      case assigns.state do
        "loading" -> "Loading"
        "empty" -> "No results"
        "error" -> "Could not load results"
        "ready" -> nil
      end

    assigns = assign(assigns, :state_title, assigns.title || default_title)

    ~H"""
    <div id={@id} class={["jidoka-workspace-state", @class]} {@rest}>
      <span class="jidoka-visually-hidden" role="status" aria-atomic="true">
        {if @state != "ready", do: @state_title}
      </span>
      <div class="jidoka-stack" aria-busy={to_string(@state == "loading")}>
        <.progress :if={@state == "loading"} id={@id <> "-progress"} label={@state_title} />
        <.empty_state
          :if={@state == "empty"}
          title={@state_title}
          description={@description}
        >
          <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
        </.empty_state>
        <.alert
          :if={@state == "error"}
          id={@id <> "-error"}
          tone="danger"
          title={@state_title}
        >
          <:actions :if={@actions != []}>{render_slot(@actions)}</:actions>
          {@description}
        </.alert>
        {if @state == "ready", do: render_slot(@inner_block)}
      </div>
    </div>
    """
  end
end
