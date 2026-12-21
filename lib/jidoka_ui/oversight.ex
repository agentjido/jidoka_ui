defmodule Jidoka.UI.Oversight do
  @moduledoc """
  Human-in-the-loop views: approval requests and the approval inbox, input
  requests, steering, edit before send, undo, and feedback on output.

  The host checks access, runs every action, and handles every event.
  """
  use Phoenix.Component

  alias Jidoka.UI.{Button, Feedback, Icon}

  # ---------------------------------------------------------------- H1

  @doc """
  Asks a person to approve one exact action. It shows the agent, the target,
  the permission, the expected effect, and the revision. The person can allow
  once, allow always for this scope, or deny. A stale revision disables
  Allow and says why.
  """
  attr(:id, :string, required: true)
  attr(:agent, :string, required: true)
  attr(:action, :string, required: true, doc: "The action in plain words.")
  attr(:target, :string, required: true)
  attr(:permission, :string, required: true)
  attr(:effect, :string, required: true)
  attr(:revision, :any, default: nil)
  attr(:stale, :boolean, default: false, doc: "True when the target changed after the request.")
  attr(:requested, :string, default: nil, doc: "When the agent asked, as text.")
  attr(:allow_always, :boolean, default: true, doc: "Shows Allow always.")

  attr(:on_decide, :any,
    required: true,
    doc:
      "Event for the decision. Sent with `%{\"id\" => id, \"decision\" => \"once\" | \"always\" | \"deny\", \"revision\" => revision}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:evidence, doc: "Evidence for the decision.")

  @spec approval_request(map()) :: Phoenix.LiveView.Rendered.t()
  def approval_request(assigns) do
    ~H"""
    <section
      id={@id}
      class={["jidoka-approval-request", @class]}
      data-stale={@stale}
      aria-labelledby={@id <> "-title"}
      {@rest}
    >
      <header>
        <Icon.icon name="approval" size="20" />
        <h3 id={@id <> "-title"}>{@agent} asks to {@action}</h3>
        <span :if={@requested} class="jidoka-caption">{@requested}</span>
      </header>
      <dl class="jidoka-approval-request__scope">
        <div>
          <dt>Target</dt><dd>{@target}</dd>
        </div>
        <div>
          <dt>Permission</dt><dd><code>{@permission}</code></dd>
        </div>
        <div>
          <dt>Expected effect</dt><dd>{@effect}</dd>
        </div>
        <div :if={@revision}>
          <dt>Revision</dt><dd class="jidoka-numeric">{@revision}</dd>
        </div>
      </dl>
      <div :if={@evidence != []} class="jidoka-approval-request__evidence">
        {render_slot(@evidence)}
      </div>
      <p :if={@stale} class="jidoka-approval-request__stale" role="status">
        The target changed after this request. Ask the agent to check it again before you allow it.
      </p>
      <div class="jidoka-actions" role="group" aria-label="Decision">
        <Button.button
          phx-click={@on_decide}
          phx-value-id={@id}
          phx-value-decision="once"
          phx-value-revision={@revision}
          disabled={@stale}
        >
          Allow once
        </Button.button>
        <Button.button
          :if={@allow_always}
          variant="secondary"
          phx-click={@on_decide}
          phx-value-id={@id}
          phx-value-decision="always"
          phx-value-revision={@revision}
          disabled={@stale}
        >
          Allow always for {@permission}
        </Button.button>
        <Button.button
          variant="danger-outline"
          phx-click={@on_decide}
          phx-value-id={@id}
          phx-value-decision="deny"
          phx-value-revision={@revision}
        >
          Deny
        </Button.button>
      </div>
    </section>
    """
  end

  # ---------------------------------------------------------------- H2

  @doc """
  Lists queued decisions across agents. A person can select requests and
  allow or deny them together. Stale requests are marked and cannot be
  selected for Allow.
  """
  attr(:id, :string, required: true)

  attr(:requests, :list,
    required: true,
    doc: "Maps with `:id`, `:agent`, `:action`, `:target`, `:age`, and optional `:stale`."
  )

  attr(:selected, :list, default: [], doc: "Selected request IDs.")

  attr(:on_select, :any,
    default: nil,
    doc: "Form change event. Sent with `%{\"selected\" => [id]}`."
  )

  attr(:on_batch, :any,
    default: nil,
    doc: "Event for a batch decision. Sent with `%{\"decision\" => \"allow\" | \"deny\"}`."
  )

  attr(:on_open, :any,
    default: nil,
    doc: "Event to open one request. Sent with `%{\"id\" => id}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec approval_inbox(map()) :: Phoenix.LiveView.Rendered.t()
  def approval_inbox(assigns) do
    stale = Enum.count(assigns.requests, & &1[:stale])
    selected_stale = Enum.any?(assigns.requests, &(&1[:stale] && &1.id in assigns.selected))
    assigns = assign(assigns, stale_count: stale, selected_stale: selected_stale)

    ~H"""
    <section id={@id} class={["jidoka-approval-inbox", @class]} aria-label="Approval inbox" {@rest}>
      <div class="jidoka-approval-inbox__bar" role="toolbar" aria-label="Batch decision">
        <span role="status" class="jidoka-numeric">{inbox_summary(@requests, @stale_count, @selected)}</span>
        <Button.button
          :if={@on_batch}
          phx-click={@on_batch}
          phx-value-decision="allow"
          disabled={@selected == [] || @selected_stale}
        >
          Allow selected
        </Button.button>
        <Button.button
          :if={@on_batch}
          variant="danger-outline"
          phx-click={@on_batch}
          phx-value-decision="deny"
          disabled={@selected == []}
        >
          Deny selected
        </Button.button>
      </div>
      <form phx-change={@on_select} onsubmit="return false">
        <input type="hidden" name="selected[]" value="" />
        <ul>
          <li :for={request <- @requests} data-stale={request[:stale]}>
            <input
              type="checkbox"
              id={@id <> "-" <> request.id}
              name="selected[]"
              value={request.id}
              checked={request.id in @selected}
            />
            <label for={@id <> "-" <> request.id}>
              <strong>{request.agent}</strong> asks to {request.action}
              <span class="jidoka-caption">{request.target}</span>
            </label>
            <span :if={request[:stale]} class="jidoka-badge" data-tone="warning">Stale</span>
            <span class="jidoka-caption jidoka-numeric">{request[:age]}</span>
            <Button.button
              :if={@on_open}
              variant="quiet"
              phx-click={@on_open}
              phx-value-id={request.id}
              aria-label={"Open the request from " <> request.agent}
            >
              Open
            </Button.button>
          </li>
        </ul>
      </form>
    </section>
    """
  end

  defp inbox_summary(requests, stale, selected) do
    stale_text = if stale > 0, do: ", #{stale} stale", else: ""
    "#{length(requests)} waiting#{stale_text}. #{length(selected)} selected."
  end

  # ---------------------------------------------------------------- H3

  @doc """
  The agent pauses and asks for input with a typed form: a choice, text, or
  a file. The run continues after the host handles the submit event.
  """
  attr(:id, :string, required: true)
  attr(:agent, :string, required: true)
  attr(:question, :string, required: true)
  attr(:kind, :string, values: ~w(choice text file), default: "text")
  attr(:options, :list, default: [], doc: "Options for a choice: `{label, value}` tuples.")
  attr(:reason, :string, default: nil, doc: "Why the agent needs the input.")

  attr(:on_submit, :any,
    required: true,
    doc: "Form submit event. Sent with `%{\"item_id\" => id, \"answer\" => value}`."
  )

  attr(:on_skip, :any, default: nil, doc: "Event for Skip. Sent with `%{\"id\" => id}`.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec input_request(map()) :: Phoenix.LiveView.Rendered.t()
  def input_request(assigns) do
    ~H"""
    <form
      id={@id}
      class={["jidoka-input-request", @class]}
      phx-submit={@on_submit}
      aria-labelledby={@id <> "-question"}
      {@rest}
    >
      <input type="hidden" name="item_id" value={@id} />
      <p class="jidoka-caption"><Icon.icon name="agent" /> {@agent} is waiting for you</p>
      <p :if={@kind != "choice"} id={@id <> "-question"} class="jidoka-input-request__question">
        <label for={@id <> "-answer"}>{@question}</label>
      </p>
      <p :if={@reason} class="jidoka-caption">{@reason}</p>
      <fieldset :if={@kind == "choice"}>
        <legend id={@id <> "-question"} class="jidoka-input-request__question">{@question}</legend>
        <label :for={{label, value} <- @options} class="jidoka-choice">
          <input type="radio" name="answer" value={value} required /> {label}
        </label>
      </fieldset>
      <textarea
        :if={@kind == "text"}
        id={@id <> "-answer"}
        name="answer"
        class="jidoka-input"
        rows="3"
        required
      ></textarea>
      <input
        :if={@kind == "file"}
        id={@id <> "-answer"}
        type="file"
        name="answer"
        class="jidoka-input"
        required
      />
      <div class="jidoka-actions">
        <Button.button type="submit">Send answer</Button.button>
        <Button.button :if={@on_skip} variant="quiet" phx-click={@on_skip} phx-value-id={@id}>
          Skip
        </Button.button>
      </div>
    </form>
    """
  end

  # ---------------------------------------------------------------- H4

  @doc """
  Steers a running agent. The person can add guidance for the next step,
  redirect the agent to a new goal, or stop it.
  """
  attr(:id, :string, required: true)
  attr(:agent, :string, required: true)
  attr(:step, :string, default: nil, doc: "The current step, as text.")
  attr(:state, :string, values: ~w(running paused stopped), default: "running")

  attr(:on_steer, :any,
    required: true,
    doc:
      "Form submit event. Sent with `%{\"item_id\" => id, \"mode\" => \"guide\" | \"redirect\", \"text\" => text}`."
  )

  attr(:on_stop, :any, default: nil, doc: "Event for Stop. Sent with `%{\"id\" => id}`.")

  attr(:on_pause_toggle, :any,
    default: nil,
    doc: "Event for Pause and Resume. Sent with `%{\"id\" => id}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec steer(map()) :: Phoenix.LiveView.Rendered.t()
  def steer(assigns) do
    ~H"""
    <form id={@id} class={["jidoka-steer", @class]} phx-submit={@on_steer} data-state={@state} {@rest}>
      <input type="hidden" name="item_id" value={@id} />
      <div class="jidoka-steer__status" role="status">
        <Feedback.status_indicator
          state={if @state == "running", do: "running", else: "incomplete"}
          label={"#{@agent} is #{@state}"}
        />
        <span :if={@step} class="jidoka-caption">Now: {@step}</span>
      </div>
      <fieldset class="jidoka-steer__mode">
        <legend class="jidoka-visually-hidden">Kind of steering</legend>
        <label class="jidoka-choice">
          <input type="radio" name="mode" value="guide" checked /> Add guidance
        </label>
        <label class="jidoka-choice"><input type="radio" name="mode" value="redirect" /> Redirect</label>
      </fieldset>
      <label for={@id <> "-text"} class="jidoka-visually-hidden">Guidance for {@agent}</label>
      <textarea
        id={@id <> "-text"}
        name="text"
        class="jidoka-input"
        rows="2"
        placeholder="The agent reads this before its next step."
        required
      ></textarea>
      <div class="jidoka-actions">
        <Button.button type="submit" disabled={@state == "stopped"}>
          <:start_icon><Icon.icon name="send" /></:start_icon>
          Send to {@agent}
        </Button.button>
        <Button.button
          :if={@on_pause_toggle && @state != "stopped"}
          variant="secondary"
          phx-click={@on_pause_toggle}
          phx-value-id={@id}
        >
          <:start_icon>
            <Icon.icon name={if @state == "paused", do: "play", else: "pause"} />
          </:start_icon>
          {if @state == "paused", do: "Resume", else: "Pause"}
        </Button.button>
        <Button.button
          :if={@on_stop && @state != "stopped"}
          variant="danger-outline"
          phx-click={@on_stop}
          phx-value-id={@id}
        >
          <:start_icon><Icon.icon name="stop" /></:start_icon>
          Stop
        </Button.button>
      </div>
    </form>
    """
  end

  # ---------------------------------------------------------------- H5

  @doc """
  The agent drafts and the person edits, then approves. The draft is an
  editable field. A changed draft says "Edited by you" so the agent and the
  audit log can tell.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, required: true, doc: "For example \"Reply to the release thread\".")
  attr(:agent, :string, required: true)
  attr(:draft, :string, required: true)

  attr(:original, :string,
    default: nil,
    doc: "The agent's first draft. Used to show the edited state."
  )

  attr(:destination, :string, default: nil, doc: "Where the approved text goes.")

  attr(:on_change, :any,
    default: nil,
    doc: "Form change event. Sent with `%{\"item_id\" => id, \"draft\" => text}`."
  )

  attr(:on_approve, :any,
    required: true,
    doc: "Form submit event. Sent with `%{\"item_id\" => id, \"draft\" => text}`."
  )

  attr(:on_discard, :any, default: nil, doc: "Event for Discard. Sent with `%{\"id\" => id}`.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec draft_review(map()) :: Phoenix.LiveView.Rendered.t()
  def draft_review(assigns) do
    assigns = assign(assigns, :edited, assigns.original && assigns.original != assigns.draft)

    ~H"""
    <form
      id={@id}
      class={["jidoka-draft-review", @class]}
      phx-change={@on_change}
      phx-submit={@on_approve}
      {@rest}
    >
      <input type="hidden" name="item_id" value={@id} />
      <header>
        <h3><label for={@id <> "-draft"}>{@title}</label></h3>
        <span class="jidoka-caption">
          Drafted by {@agent}<span :if={@edited}>. <strong>Edited by you</strong></span>
        </span>
      </header>
      <textarea id={@id <> "-draft"} name="draft" class="jidoka-input" rows="6">{@draft}</textarea>
      <p :if={@destination} class="jidoka-caption">Approve sends this text to {@destination}.</p>
      <div class="jidoka-actions">
        <Button.button type="submit">Approve and send</Button.button>
        <Button.button :if={@on_discard} variant="quiet" phx-click={@on_discard} phx-value-id={@id}>
          Discard
        </Button.button>
      </div>
    </form>
    """
  end

  # ---------------------------------------------------------------- H6

  @doc """
  Offers Undo for an agent action within a time window. It states the action
  and the time left in text. After the window, Undo is gone and the text
  says the action is final.
  """
  attr(:id, :string, required: true)
  attr(:message, :string, required: true, doc: "For example \"Archived 12 threads\".")
  attr(:remaining, :string, default: nil, doc: "Time left, as text. Nil when the window closed.")

  attr(:on_undo, :any,
    required: true,
    doc: "Event for Undo. Sent with `%{\"id\" => id}`."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec undo_notice(map()) :: Phoenix.LiveView.Rendered.t()
  def undo_notice(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-undo-notice", @class]} role="status" {@rest}>
      <span>{@message}.</span>
      <span :if={@remaining} class="jidoka-caption jidoka-numeric">Undo is available for {@remaining}.</span>
      <span :if={!@remaining} class="jidoka-caption">This action is final.</span>
      <Button.button :if={@remaining} variant="secondary" phx-click={@on_undo} phx-value-id={@id}>
        <:start_icon><Icon.icon name="undo" /></:start_icon>
        Undo
      </Button.button>
    </div>
    """
  end

  # ---------------------------------------------------------------- H7

  @doc """
  Collects feedback on agent output: a rating, a reason, and an optional
  correction. The host stores it with the run.
  """
  attr(:id, :string, required: true)
  attr(:rating, :string, values: [nil, "up", "down"], default: nil)
  attr(:reasons, :list, default: ["Wrong", "Incomplete", "Unsafe", "Not useful"])

  attr(:on_rate, :any,
    required: true,
    doc: "Event for a rating. Sent with `%{\"id\" => id, \"rating\" => \"up\" | \"down\"}`."
  )

  attr(:on_submit, :any,
    default: nil,
    doc:
      "Form submit event. Sent with `%{\"item_id\" => id, \"reason\" => reason, \"correction\" => text}`."
  )

  attr(:submitted, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec feedback(map()) :: Phoenix.LiveView.Rendered.t()
  def feedback(assigns) do
    ~H"""
    <div id={@id} class={["jidoka-output-feedback", @class]} {@rest}>
      <div role="group" aria-label="Rate this answer" class="jidoka-output-feedback__rate">
        <Button.button
          variant="filter"
          aria-pressed={to_string(@rating == "up")}
          phx-click={@on_rate}
          phx-value-id={@id}
          phx-value-rating="up"
        >
          Helpful
        </Button.button>
        <Button.button
          variant="filter"
          aria-pressed={to_string(@rating == "down")}
          phx-click={@on_rate}
          phx-value-id={@id}
          phx-value-rating="down"
        >
          Not helpful
        </Button.button>
      </div>
      <form :if={@rating == "down" && @on_submit && !@submitted} phx-submit={@on_submit}>
        <input type="hidden" name="item_id" value={@id} />
        <fieldset>
          <legend>What was wrong?</legend>
          <label :for={reason <- @reasons} class="jidoka-choice">
            <input type="radio" name="reason" value={reason} required /> {reason}
          </label>
        </fieldset>
        <label for={@id <> "-correction"}>Correction (optional)</label>
        <textarea id={@id <> "-correction"} name="correction" class="jidoka-input" rows="2"></textarea>
        <Button.button type="submit" variant="secondary">Send feedback</Button.button>
      </form>
      <p :if={@submitted} role="status" class="jidoka-caption">
        Thank you. The feedback is saved with this run.
      </p>
    </div>
    """
  end
end
