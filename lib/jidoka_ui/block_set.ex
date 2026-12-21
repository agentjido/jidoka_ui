defmodule Jidoka.UI.BlockSet do
  @moduledoc """
  LiveView renderer for `Jidoka.UI.Blocks`. Only the server supplies block
  data. Handle `jido_ui.action` with `Jidoka.UI.Interaction.from_params/1`.
  Handle `jido_ui.selector` with `selector_interaction/2`. In both cases,
  route against the server-held surface, then check current access and input.
  """
  use Phoenix.Component
  @behaviour Jidoka.UI.LiveView.ComponentSet
  alias Jidoka.UI.{
    Blocks,
    Button,
    Chat,
    Collection,
    ComponentSet,
    Feedback,
    Inference,
    Layout,
    RecordEditor,
    Review
  }

  alias Jidoka.UI.Error
  alias Jidoka.UI.Interaction

  alias Phoenix.LiveView.JS

  @impl true
  defdelegate catalog(), to: Blocks

  @impl true
  def render(%{node: %{component: id, props: %{"data" => data}}} = assigns)
      when id in ~w(review.scope review.evidence record.list record.form chat.transcript chat.composer inference.selector) do
    actions = if assigns.region.status in [:busy, :complete], do: %{}, else: assigns.events
    block(Map.merge(assigns, %{data: data, actions: actions}))
  end

  def render(assigns), do: ComponentSet.render(assigns)

  defp block(%{node: %{component: "review.scope"}} = assigns) do
    ~H"""
    <div class="jidoka-stack" id={@dom_id}>
      <Review.permission_scope
        target={@data["target"]}
        permission={@data["permission"]}
        effect={@data["effect"]}
        source={@data["source"]}
      />
      <.inspect_action action={@actions["inspect"]} target={@target} />
    </div>
    """
  end

  defp block(%{node: %{component: "review.evidence"}} = assigns) do
    ~H"""
    <Review.evidence_panel title={@data["title"]} id={@dom_id}>
      <p>{@data["text"]}</p>
      <small>{@data["freshness"]}</small>
      <.inspect_action action={@actions["inspect"]} target={@target} />
    </Review.evidence_panel>
    """
  end

  defp block(%{node: %{component: "record.list"}} = assigns) do
    ~H"""
    <Collection.record_page
      id={@dom_id}
      page={@data}
      on_edit={@actions["edit"] && fn id -> push(@actions["edit"], @target, %{"id" => id}) end}
      on_previous={push(@actions["previous"], @target)}
      on_next={push(@actions["next"], @target)}
    />
    """
  end

  defp block(%{node: %{component: "record.form"}} = assigns) do
    ~H"""
    <RecordEditor.field_form
      id={@dom_id}
      label={@data["label"]}
      fields={@data["fields"]}
      name="values[fields]"
      on_submit={push(@actions[@data["mode"]], @target)}
    />
    """
  end

  defp block(%{node: %{component: "chat.transcript"}} = assigns) do
    ~H"""
    <Chat.transcript id={@dom_id} label={@data["label"]}>
      <:history :if={@data["older"] && @actions["history"]}>
        <Button.button variant="quiet" phx-click={push(@actions["history"], @target)}>Earlier messages</Button.button>
      </:history>
      <p :if={@data["messages"] == []}>No messages yet.</p>
      <Chat.message
        :for={msg <- @data["messages"]}
        id={"#{@dom_id}-msg-#{msg["id"]}"}
        role={msg["role"]}
        author={msg["author"]}
        text={msg["text"]}
      />
    </Chat.transcript>
    """
  end

  defp block(%{node: %{component: "chat.composer"}} = assigns) do
    form = to_form(%{"text" => assigns.data["draft"]}, as: "values", id: assigns.dom_id)
    assigns = Map.merge(assigns, %{form: form, action: assigns.actions["send"]})

    ~H"""
    <form id={@dom_id<>"-form"} phx-submit={push(@action, @target)}>
      <Feedback.alert :if={@data["error"]} id={@dom_id<>"-error"} tone="danger" urgency="assertive">
        {@data["error"]}
      </Feedback.alert>
      <Chat.composer id={@dom_id} label={@data["label"]} field={@form[:text]} disabled={!@action}>
        <:actions><Button.button type="submit" disabled={!@action}>Send</Button.button></:actions>
      </Chat.composer>
    </form>
    """
  end

  defp block(%{node: %{component: "inference.selector"}} = assigns) do
    draft = Map.take(assigns.data, ["source_id", "model_id"])
    form = to_form(draft, as: "values", id: assigns.dom_id)

    params = %{
      surface_id: assigns.surface.id,
      region_id: assigns.region.id,
      region_revision: assigns.region.revision,
      node: assigns.node.id
    }

    assigns = Map.merge(assigns, %{form: form, params: params, sources: sources(assigns.data)})

    ~H"""
    <fieldset disabled={!@actions["change"]} class="jidoka-node-choices">
      <Inference.selector
        id={@dom_id}
        form={@form}
        sources={@sources}
        target={@target}
        error={@data["error"]}
        show_heading={false}
        on_scan={nil}
        save_disabled={!@actions["save"]}
        test_disabled={!@actions["test"]}
        on_change={JS.push("jido_ui.selector", value: Map.put(@params, :intent, "change"))}
        on_submit={JS.push("jido_ui.selector", value: @params)}
      />
    </fieldset>
    """
  end

  defp inspect_action(assigns) do
    ~H"""
    <Layout.toolbar :if={@action}>
      <Button.button variant="secondary" phx-click={push(@action, @target)}>Inspect</Button.button>
    </Layout.toolbar>
    """
  end

  defp push(action, target, values \\ nil)
  defp push(nil, _, _), do: nil

  defp push(action, target, values) do
    params = Map.take(action, [:surface_id, :region_id, :region_revision, :action_id])
    params = if values, do: Map.put(params, :values, values), else: params
    JS.push(action.event, value: params, target: target)
  end

  @doc "Resolve a selector intent against the server-owned node. Route the result against the same surface."
  @spec selector_interaction(Jidoka.UI.Surface.t(), map()) ::
          {:ok, Interaction.t()} | {:error, Error.t()}
  def selector_interaction(surface, params) do
    with %{"node" => id, "intent" => key, "region_id" => region_id}
         when key in ~w(change test save) <- params,
         %{nodes: nodes} <- surface.regions[region_id],
         %{component: "inference.selector", events: events} <- nodes[id],
         action when is_binary(action) <- events[key] do
      # Phoenix adds these flags for fields the user has not touched yet.
      # Leave unknown input keys intact for the capability check.
      values = Map.get(params, "values", %{})

      values =
        if is_map(values),
          do: Map.drop(values, ~w(_unused_model_id _unused_source_id)),
          else: values

      Interaction.from_params(Map.merge(params, %{"action_id" => action, "values" => values}))
    else
      _ -> {:error, Error.new(:unknown_action, "Unavailable selector event")}
    end
  end

  @doc "Converts validated selector data to the existing inference source format."
  @spec sources(map()) :: [map()]
  def sources(%{"sources" => sources}) do
    kinds = %{"local" => :local, "api" => :api, "harness" => :harness}
    statuses = %{"ready" => :ready, "unavailable" => :unavailable, "unverified" => :unverified}

    for source <- sources do
      %{
        id: source["id"],
        label: source["label"],
        kind: Map.fetch!(kinds, source["kind"]),
        status: Map.fetch!(statuses, source["status"]),
        models: Enum.map(source["models"], &%{id: &1["id"], label: &1["label"]})
      }
    end
  end
end
