defmodule JidokaUIStorybook.Demo.ManualBlocks do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI.{
    BlockSet,
    Button,
    Chat,
    Collection,
    Feedback,
    Inference,
    Layout,
    RecordEditor,
    Review
  }

  alias Phoenix.LiveView.JS

  embed_templates "manual/*"

  @sources (for name <- ~w(review record chat inference), into: %{} do
              path = Path.join(__DIR__, "manual/#{name}.html.heex")
              @external_resource path
              {name, File.read!(path)}
            end)

  def source("workspace"),
    do: Enum.map_join(~w(review record chat inference), "\n", &Map.fetch!(@sources, &1))

  def source("small_chat_room"), do: @sources["chat"]
  def source("approval_review"), do: @sources["review"]
  def source("inference_settings"), do: @sources["inference"]
  def source(name) when name in ~w(decisions record_workbench), do: @sources["record"]

  # Keep this independent of the generated layout. Only the sample data and
  # the local event handler are shared with the authored previews.
  def panel(assigns) do
    data = assigns.data
    chat = data["chat"]["composer"]
    picker = data["inference"]["selector"]
    prefix = "manual-" <> assigns.room
    route = %{surface_id: prefix, region_id: assigns.name, region_revision: assigns.revision}

    assigns =
      assign(assigns,
        prefix: prefix,
        on_history: action(route, if(assigns.name == "workspace", do: "older", else: "history")),
        on_send: action(route, "send"),
        on_inspect: action(route, "inspect"),
        on_edit: unless(assigns.denied, do: fn id -> action(route, "edit", %{id: id}) end),
        on_previous: unless(assigns.denied, do: action(route, "previous")),
        on_next: unless(assigns.denied, do: action(route, "next")),
        on_submit: unless(assigns.denied, do: action(route, data["record"]["form"]["mode"])),
        scope: data["review"]["scope"],
        evidence: data["review"]["evidence"],
        page: data["record"]["list"],
        editor: data["record"]["form"],
        history: data["chat"]["transcript"],
        composer: chat,
        message: to_form(%{"text" => chat["draft"]}, as: "values", id: prefix <> "-message"),
        picker:
          to_form(Map.take(picker, ["model_id", "source_id"]),
            as: "values",
            id: prefix <> "-picker"
          ),
        sources: BlockSet.sources(picker),
        on_change:
          JS.push("jido_ui.selector",
            value: Map.merge(route, %{node: "picker", intent: "change"})
          ),
        on_select: JS.push("jido_ui.selector", value: Map.put(route, :node, "picker"))
      )

    ~H"""
    <div class="jidoka-stack jidoka-node-stack" data-gap="medium">
      <%= case @name do %>
        <% "workspace" -> %>
          {review(assigns)}
          {record(assigns)}
          {chat(assigns)}
          {inference(assigns)}
        <% "small_chat_room" -> %>
          <h2 class="jidoka-node-heading">Discussion</h2>
          {chat(assigns)}
        <% "approval_review" -> %>
          <h2 class="jidoka-node-heading">Review request</h2>
          {review(assigns)}
        <% "inference_settings" -> %>
          <h2 class="jidoka-node-heading">Inference settings</h2>
          <p class="jidoka-node-text" data-tone="default">Choose a source for model requests.</p>
          {inference(assigns)}
        <% "record_workbench" -> %>
          <h2 class="jidoka-node-heading">Records</h2>
          {record(assigns)}
        <% "decisions" -> %>
          {record(assigns)}
      <% end %>
    </div>
    """
  end

  defp action(route, id, input \\ nil) do
    value = Map.put(route, :action_id, id)
    JS.push("jido_ui.action", value: if(input, do: Map.put(value, :values, input), else: value))
  end
end
