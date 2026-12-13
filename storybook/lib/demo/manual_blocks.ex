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

  def source(group), do: Map.fetch!(@sources, group)

  # Keep controls independent. The heading, sample data and
  # the local event handler are shared with the authored previews.
  def panel(assigns) do
    prefix = "manual-" <> assigns.room
    route = %{surface_id: prefix, region_id: assigns.name, region_revision: assigns.revision}

    assigns = assign(assigns, prefix: prefix, route: route)

    ~H"""
    <div class="jidoka-stack jidoka-node-stack" data-gap="medium">
      <%= if @name == "workspace" do %>
        <%= for group <- ~w(review record chat inference) do %>
          {part(assign(assigns, :group, group))}
        <% end %>
      <% else %>
        <h2 :if={@heading} class="jidoka-node-heading">{@heading}</h2>
        <p :if={@text} class="jidoka-node-text" data-tone="default">{@text}</p>
        {part(assigns)}
      <% end %>
    </div>
    """
  end

  defp part(%{group: "chat", data: %{"chat" => chat}} = assigns) do
    history = if assigns.name == "workspace", do: "older", else: "history"

    assigns
    |> assign(
      history: chat["transcript"],
      composer: chat["composer"],
      on_history: action(assigns.route, history),
      on_send: action(assigns.route, "send"),
      message:
        to_form(%{"text" => chat["composer"]["draft"]},
          as: "values",
          id: assigns.prefix <> "-message"
        )
    )
    |> chat()
  end

  defp part(
         %{group: "record", data: %{"record" => record}, route: route, denied: denied} = assigns
       ) do
    assigns
    |> assign(
      page: record["list"],
      editor: record["form"],
      on_edit: unless(denied, do: fn id -> action(route, "edit", %{id: id}) end),
      on_previous: unless(denied, do: action(route, "previous")),
      on_next: unless(denied, do: action(route, "next")),
      on_submit: unless(denied, do: action(route, record["form"]["mode"]))
    )
    |> record()
  end

  defp part(%{group: "review", data: %{"review" => review}} = assigns) do
    assigns
    |> assign(
      scope: review["scope"],
      evidence: review["evidence"],
      on_inspect: action(assigns.route, "inspect")
    )
    |> review()
  end

  defp part(%{group: "inference", data: %{"inference" => %{"selector" => picker}}} = assigns) do
    route = Map.put(assigns.route, :node, "picker")

    assigns
    |> assign(
      picker:
        to_form(Map.take(picker, ["model_id", "source_id"]),
          as: "values",
          id: assigns.prefix <> "-picker"
        ),
      sources: BlockSet.sources(picker),
      error: picker["error"],
      on_change: JS.push("jido_ui.selector", value: Map.put(route, :intent, "change")),
      on_select: JS.push("jido_ui.selector", value: route)
    )
    |> inference()
  end

  defp action(route, id, input \\ nil) do
    value = Map.put(route, :action_id, id)
    JS.push("jido_ui.action", value: if(input, do: Map.put(value, :values, input), else: value))
  end
end
