defmodule Jidoka.UI.Review do
  @moduledoc "Evidence and approval surfaces. The host checks access and runs actions."
  use Phoenix.Component

  alias Jidoka.UI.{Button, Content, Data, Feedback, Layout, Navigation}
  alias Jidoka.UI.Chelekom.AlertDialog

  @doc "Displays evidence and optional links. Use a work plane when inspection is the main task."
  attr(:title, :string, default: "Evidence")
  attr(:surface, :string, values: ~w(well work-plane), default: "well")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  slot :source do
    attr(:href, :string, required: true)
  end

  @spec evidence_panel(map()) :: Phoenix.LiveView.Rendered.t()
  def evidence_panel(assigns) do
    ~H"""
    <Layout.panel
      title={@title}
      surface={@surface}
      class={["jidoka-evidence-panel", @class]}
      data-object="evidence"
      {@rest}
    >
      {render_slot(@inner_block)}
      <ul :if={@source != []} class="jidoka-source-list">
        <li :for={source <- @source}>
          <Navigation.link href={source.href}>{render_slot(source)}</Navigation.link>
        </li>
      </ul>
    </Layout.panel>
    """
  end

  @doc "Shows the exact scope of a proposed action before approval."
  attr(:target, :string, required: true)
  attr(:permission, :string, required: true)
  attr(:effect, :string, required: true)
  attr(:source, :string, default: nil)
  attr(:target_label, :string, default: "Target")
  attr(:permission_label, :string, default: "Required permission")
  attr(:effect_label, :string, default: "Expected effect")
  attr(:source_label, :string, default: "Expected source")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec permission_scope(map()) :: Phoenix.LiveView.Rendered.t()
  def permission_scope(assigns) do
    ~H"""
    <Data.facts class={["jidoka-permission-scope", @class]} {@rest}>
      <:item label={@target_label}>{@target}</:item>
      <:item :if={@source} label={@source_label}>{@source}</:item>
      <:item label={@permission_label}>{@permission}</:item>
      <:item label={@effect_label}>{@effect}</:item>
    </Data.facts>
    """
  end

  @doc "Groups review actions and explains why an action is pending or disabled."
  attr(:label, :string, default: "Review actions")
  attr(:message, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec action_bar(map()) :: Phoenix.LiveView.Rendered.t()
  def action_bar(assigns) do
    ~H"""
    <Layout.toolbar role="group" aria-label={@label} class={["jidoka-review-actions", @class]} {@rest}>
      <span :if={@message} role="status">{@message}</span>
      <div class="jidoka-actions">{render_slot(@inner_block)}</div>
    </Layout.toolbar>
    """
  end

  @doc """
  Requests an explicit decision with Chelekom focus trapping. Put a cancel
  control with `data-close` before the confirm control so Cancel receives focus.
  For a controlled dialog, handle the optional event with an `open` boolean.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:description, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:disabled, :boolean, default: false)

  attr(:on_open_change, :string,
    default: nil,
    doc: "Reports the review dialog state as a boolean `open` value."
  )

  attr(:target, :string, default: nil)
  attr(:trigger_attrs, :map, default: %{}, doc: "ID and HTML attributes for the trigger button.")
  attr(:trigger_class, :any, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:trigger)
  slot(:inner_block)
  slot(:actions, required: true)

  @spec confirmation_dialog(map()) :: Phoenix.LiveView.Rendered.t()
  def confirmation_dialog(assigns) do
    ~H"""
    <AlertDialog.alert_dialog
      id={@id}
      open={@open}
      disabled={@disabled}
      on_open_change={@on_open_change}
      on_open_change_target={@target || "##{@id}"}
      class={["jidoka-confirmation", @class]}
      trigger_class={["jidoka-button", @trigger_class]}
      trigger_attrs={@trigger_attrs}
      {@rest}
    >
      <:trigger :if={@trigger != []}>{render_slot(@trigger)}</:trigger>
      <:title>{@title}</:title>
      <:description>{@description}</:description>
      <:actions>{render_slot(@actions)}</:actions>
      {render_slot(@inner_block)}
    </AlertDialog.alert_dialog>
    """
  end

  @doc """
  Shows evidence, the action scope, and a confirmation for one reviewed revision.

  Pass `action` with `id`, `revision`, `target`, `permission`, `effect`, and
  optional `source`. Capture that map in `reviewed` when the dialog opens.
  Keep it stable while the dialog is open. Confirm sends `%{"id" => id,
  "revision" => revision}`. Check the actor, the permitted action, and the
  current revision in the host before performing the action.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Approval")
  attr(:dialog_title, :string, required: true)
  attr(:description, :string, default: "Check the target and permission before you approve.")
  attr(:action, :map, required: true)
  attr(:reviewed, :map, default: nil)
  attr(:open, :boolean, default: false)
  attr(:available, :boolean, default: true)

  attr(:on_open_change, :string,
    required: true,
    doc:
      "Event pushed when the dialog opens or closes, with `%{\"open\" => boolean}`. The host sets `open`."
  )

  attr(:on_confirm, :string,
    required: true,
    doc:
      "Event sent by the confirm button with `%{\"id\" => id, \"revision\" => revision}` as strings. Reject a stale revision."
  )

  attr(:target, :string, default: nil)
  attr(:trigger_label, :string, default: "Review approval")
  attr(:confirm_label, :string, default: "Approve")
  attr(:result, :map, default: nil, doc: "Host result with message, tone, and optional title.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:evidence)
  slot(:actions)
  slot(:dialog_actions)
  slot(:recovery)

  @spec approval_panel(map()) :: Phoenix.LiveView.Rendered.t()
  def approval_panel(assigns) do
    assigns = assign(assigns, :scope, assigns.reviewed || assigns.action)

    ~H"""
    <Layout.panel
      id={@id <> "-panel"}
      title={@title}
      class={["jidoka-approval-panel", @class]}
      {@rest}
    >
      <.permission_scope
        target={@action.target}
        permission={@action.permission}
        effect={@action.effect}
        source={@action[:source]}
      />
      {render_slot(@evidence)}
      <Feedback.alert
        :if={@result}
        id={@id <> "-result"}
        title={@result[:title]}
        tone={@result.tone}
        urgency="polite"
      >
        {@result.message}
        <:actions :if={@recovery != []}>{render_slot(@recovery)}</:actions>
      </Feedback.alert>
      <.action_bar message={"Current revision #{@action.revision}"}>
        <.confirmation_dialog
          id={@id}
          title={@dialog_title}
          description={@description}
          open={@open}
          disabled={!@available && !@open}
          on_open_change={@on_open_change}
          target={@target}
        >
          <:trigger>{@trigger_label}</:trigger>
          <p>Reviewed revision {@scope.revision}</p>
          <.permission_scope
            target={@scope.target}
            permission={@scope.permission}
            effect={@scope.effect}
            source={@scope[:source]}
          />
          <:actions>
            <Button.button variant="secondary" data-close>Cancel</Button.button>
            {render_slot(@dialog_actions)}
            <Button.button
              phx-click={@on_confirm}
              phx-target={@target}
              phx-value-id={@scope.id}
              phx-value-revision={@scope.revision}
              disabled={!@open || is_nil(@reviewed)}
            >
              {@confirm_label}
            </Button.button>
          </:actions>
        </.confirmation_dialog>
        {render_slot(@actions)}
      </.action_bar>
    </Layout.panel>
    """
  end

  @doc "Summarizes a run with a host-supplied state, identifier, and start time."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:run_id, :string, required: true)
  attr(:state, :string, required: true)
  attr(:state_label, :string, default: nil)
  attr(:started_at, DateTime, default: nil)
  attr(:surface, :string, values: ~w(well work-plane), default: "work-plane")
  slot(:inner_block)

  @spec run_summary(map()) :: Phoenix.LiveView.Rendered.t()
  def run_summary(assigns) do
    ~H"""
    <Layout.panel id={@id} title={@title} surface={@surface} class="jidoka-stack">
      <Data.facts>
        <:item label="Run ID"><code class="jidoka-operator-meta">{@run_id}</code></:item>
        <:item label="Status">
          <Feedback.status_indicator state={@state} label={@state_label} />
        </:item>
        <:item :if={@started_at} label="Started">
          <Content.local_time id={@id <> "-started"} value={@started_at} class="jidoka-operator-meta" />
        </:item>
      </Data.facts>
      {render_slot(@inner_block)}
    </Layout.panel>
    """
  end

  @doc "Shows a tool call in a record list. Pass the status, time, and optional duration."
  attr(:id, :string, required: true)
  attr(:tool, :string, required: true)
  attr(:state, :string, required: true)
  attr(:at, DateTime, required: true)
  attr(:duration, :string, default: nil)
  slot(:inner_block)

  @spec tool_call_row(map()) :: Phoenix.LiveView.Rendered.t()
  def tool_call_row(assigns) do
    ~H"""
    <Data.record_row id={@id}>
      <:title><code>{@tool}</code></:title>
      <:meta>
        <Content.local_time id={@id <> "-time"} value={@at} format="time" />
        <span :if={@duration}> · {@duration}</span>
      </:meta>
      <:actions><Feedback.status_indicator state={@state} /></:actions>
      {render_slot(@inner_block)}
    </Data.record_row>
    """
  end

  @doc "Shows a revision description and an optional read-only comparison."
  attr(:id, :string, required: true)
  attr(:revision, :any, required: true)
  attr(:description, :string, required: true)
  attr(:comparison, :map, default: nil, doc: "Host comparison with label and unified diff text.")

  @spec revision_summary(map()) :: Phoenix.LiveView.Rendered.t()
  def revision_summary(assigns) do
    ~H"""
    <.evidence_panel title={"Revision #{@revision}"} id={@id}>
      <p>{@description}</p>
      <.diff_viewer
        :if={@comparison}
        id={@id <> "-diff"}
        label={@comparison.label}
        text={@comparison.text}
      />
    </.evidence_panel>
    """
  end

  @doc "Shows an escaped read-only text diff that the host supplies."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:text, :string, required: true)

  @spec diff_viewer(map()) :: Phoenix.LiveView.Rendered.t()
  def diff_viewer(assigns) do
    ~H"""
    <figure id={@id} class="jidoka-stack jidoka-diff" aria-labelledby={@id <> "-caption"}>
      <figcaption id={@id <> "-caption"}>{@label}</figcaption>
      <Content.code_block text={@text} tabindex="0" aria-label={@label} />
    </figure>
    """
  end

  @doc """
  Inspects a host-supplied artifact. Pass `name` and optional `type`, `size`,
  `href`, `text`, `revision`, `description`, and `comparison`. Supply only a
  link the current viewer can use. The host loads the file and grants access.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Artifact inspector")
  attr(:artifact, :map, default: nil)
  attr(:state, :string, values: ~w(ready loading error), default: "ready")
  attr(:message, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:recovery)

  @spec artifact_inspector(map()) :: Phoenix.LiveView.Rendered.t()
  def artifact_inspector(assigns) do
    display_state =
      if assigns.state == "ready" && !assigns.artifact, do: "empty", else: assigns.state

    assigns = assign(assigns, :display_state, display_state)

    ~H"""
    <Layout.panel
      id={@id}
      title={@title}
      class={["jidoka-inspector", @class]}
      data-object="artifact"
      {@rest}
    >
      <Data.facts :if={@artifact}>
        <:item label="File">{@artifact.name}</:item>
        <:item :if={@artifact[:type]} label="Type">{@artifact.type}</:item>
        <:item :if={@artifact[:size]} label="Size">{@artifact.size}</:item>
      </Data.facts>
      <Feedback.workspace_state
        id={@id <> "-state"}
        state={@display_state}
        title={artifact_state_title(@display_state)}
        description={@message}
      >
        <:actions :if={@recovery != []}>{render_slot(@recovery)}</:actions>
        <Content.attachments label="Artifact file">
          <:item name={@artifact.name} href={@artifact[:href]} detail={@artifact[:type]} />
        </Content.attachments>
        <Content.code_block
          :if={is_binary(@artifact[:text])}
          text={@artifact.text}
          tabindex="0"
          aria-label="File preview"
        />
        <.revision_summary
          :if={@artifact[:revision]}
          id={@id <> "-revision"}
          revision={@artifact.revision}
          description={@artifact[:description] || "Review this file revision."}
          comparison={@artifact[:comparison]}
        />
      </Feedback.workspace_state>
    </Layout.panel>
    """
  end

  defp artifact_state_title("loading"), do: "Loading artifact"
  defp artifact_state_title("error"), do: "Artifact unavailable"
  defp artifact_state_title("empty"), do: "No artifact selected"
  defp artifact_state_title("ready"), do: nil
end
