defmodule Jidoka.UI.ComponentSet do
  @moduledoc """
  Renders the original Basic catalog with Jidoka UI controls.
  Use within a Jidoka theme scope. Action targets come from the server.
  """
  use Phoenix.Component
  @behaviour Jidoka.UI.LiveView.ComponentSet
  alias Jidoka.UI.{Button, Data, Feedback, Field, Layout}
  alias Jidoka.UI.LiveView.Theme
  alias Jidoka.UI.SurfaceCatalog.Basic, as: BasicCatalog

  @impl true
  def catalog, do: BasicCatalog.catalog()

  @impl true
  def render(%{node: node} = assigns) do
    attrs =
      Theme.merge(
        assigns.theme,
        node.component,
        assigns,
        %{"id" => assigns.dom_id},
        assigns.theme_overrides
      )

    assigns
    |> Map.merge(%{
      props: node.props,
      class: attrs["class"],
      disabled: assigns.region.status in [:busy, :complete]
    })
    |> component()
  end

  defp component(%{node: %{component: "stack"}} = assigns) do
    ~H"""
    <div
      id={@dom_id}
      class={["jidoka-stack", "jidoka-node-stack", @class]}
      data-gap={@props["gap"] || "medium"}
    >
      <%= for child <- @children do %>
        {child}
      <% end %>
    </div>
    """
  end

  defp component(%{node: %{component: "action_bar"}} = assigns) do
    ~H"""
    <Layout.toolbar id={@dom_id} class={@class} role="group" aria-label="Actions">
      <%= for child <- @children do %>
        {child}
      <% end %>
    </Layout.toolbar>
    """
  end

  defp component(%{node: %{component: "heading"}} = assigns) do
    ~H"""
    <.dynamic_tag
      id={@dom_id}
      tag_name={"h#{@props["level"] || 2}"}
      class={["jidoka-node-heading", @class]}
    >
      {@props["text"]}
    </.dynamic_tag>
    """
  end

  defp component(%{node: %{component: "text"}} = assigns) do
    ~H"""
    <p id={@dom_id} class={["jidoka-node-text", @class]} data-tone={@props["tone"] || "default"}>
      {@props["text"]}
    </p>
    """
  end

  defp component(%{node: %{component: "button"}} = assigns) do
    action = unless assigns.disabled, do: assigns.events["activate"]
    assigns = Map.put(assigns, :action, action)

    ~H"""
    <Button.button
      id={@dom_id}
      class={@class}
      variant={variant(@props["variant"])}
      disabled={is_nil(@action)}
      data-risk={@action && @action.risk}
      phx-click={@action && @action.event}
      phx-target={@action && @target}
      phx-value-surface-id={@action && @action.surface_id}
      phx-value-region-id={@action && @action.region_id}
      phx-value-region-revision={@action && @action.region_revision}
      phx-value-action-id={@action && @action.action_id}
    >
      {@props["label"]}
    </Button.button>
    """
  end

  defp component(%{node: %{component: "choice_group"}} = assigns) do
    ~H"""
    <fieldset id={@dom_id} class={["jidoka-node-choices", @class]} disabled={@disabled}>
      <legend>{@props["legend"]}</legend>
      <Field.input
        :for={{option, index} <- Enum.with_index(@props["options"])}
        type="radio"
        id={"#{@dom_id}-#{index}"}
        name={"#{@dom_id}-#{safe_name(@props["name"])}"}
        label={option["label"]}
        checked={get_in(@region.metadata, ["choices", @node.id]) == option["value"]}
        value={option["value"]}
      />
    </fieldset>
    """
  end

  defp component(%{node: %{component: "notice"}} = assigns) do
    ~H"""
    <Feedback.alert
      id={@dom_id}
      class={@class}
      title={@props["title"]}
      tone={tone(@props["tone"])}
      urgency={if @props["tone"] in ["danger", "warning"], do: "assertive", else: "polite"}
    >
      {@props["text"]}
    </Feedback.alert>
    """
  end

  defp component(%{node: %{component: "key_value"}} = assigns) do
    ~H"""
    <Data.facts id={@dom_id} class={@class}>
      <:item :for={item <- @props["entries"]} label={item["label"]}>{item["value"]}</:item>
    </Data.facts>
    """
  end

  defp safe_name(name),
    do: if(Regex.match?(~r/\A[a-zA-Z0-9_-]{1,64}\z/, name), do: name, else: "choice")

  defp variant(name) when name in ~w(primary secondary quiet danger danger-outline filter),
    do: name

  defp variant(_), do: "secondary"
  defp tone("positive"), do: "success"
  defp tone(value) when value in ~w(neutral info success warning danger), do: value
  defp tone(_), do: "neutral"
end
