defmodule Jidoka.UI.Sources do
  @moduledoc "Source browsing and evidence inspection for host-owned records."
  use Phoenix.Component

  alias Jidoka.UI.{Button, Data, Feedback, Layout, Review}
  alias Jidoka.UI.Chelekom.{Drawer, ScrollArea, Splitter, Tree}

  @doc """
  Shows a source tree beside an inspector. On narrow layouts, the same details
  appear in a drawer. Pass tree nodes with `label` and `value` and supply the
  selected source with `id`, `label`, and optional `kind` and `path`.

  Selection sends `%{"values" => [id]}`. The optional drawer event sends
  `%{"open" => boolean}`. Retry sends `%{"id" => id}` for the selected source.
  The host resolves IDs and loads the evidence. The detail slot receives a
  distinct DOM ID for each layout.
  """
  attr(:id, :string, required: true)
  attr(:nodes, :list, required: true)
  attr(:source, :map, default: nil)
  attr(:title, :string, default: "Sources")
  attr(:inspector_title, :string, default: "Source details")
  attr(:state, :string, values: ~w(ready loading error), default: "ready")
  attr(:message, :string, default: nil)

  attr(:on_select, :string,
    required: true,
    doc: "Sends the selected source ID in the `values` list."
  )

  attr(:on_retry, :string,
    default: nil,
    doc: "Requests another load for the selected source `id`."
  )

  attr(:drawer_open, :boolean, default: false)

  attr(:on_drawer_change, :string,
    default: nil,
    doc: "Reports the source drawer state as a boolean `open` value."
  )

  attr(:target, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block)

  @spec browser(map()) :: Phoenix.LiveView.Rendered.t()
  def browser(assigns) do
    ~H"""
    <section id={@id} aria-label={@title} class={["jidoka-source-browser", @class]} {@rest}>
      <Splitter.splitter
        id={@id <> "-split"}
        default_size={35}
        min={30}
        max={72}
        label="Source list and details width"
      >
        <:first>
          <Layout.panel title={@title} surface="well">
            <ScrollArea.scroll_area
              :if={@nodes != []}
              id={@id <> "-list-scroll"}
              viewport_class="jidoka-source-browser__viewport"
            >
              <Tree.tree
                id={@id <> "-tree"}
                aria_label={@title}
                nodes={@nodes}
                selected={List.wrap(@source && @source.id)}
                expanded={:all}
                select_on_click
                on_select={@on_select}
                on_target={@target}
              />
            </ScrollArea.scroll_area>
            <Feedback.empty_state
              :if={@nodes == []}
              title="No matching sources"
              description="Change the filters to see other sources."
              variant="inline"
            />
          </Layout.panel>
        </:first>
        <:second>
          <.details
            id={@id <> "-inline"}
            source={@source}
            state={@state}
            message={@message}
            title={@inspector_title}
            on_retry={@on_retry}
            target={@target}
          >
            {render_slot(@inner_block, @id <> "-inline")}
          </.details>
        </:second>
      </Splitter.splitter>
      <Drawer.drawer
        id={@id <> "-drawer"}
        class="jidoka-source-browser__drawer"
        trigger_class="jidoka-button"
        open={@drawer_open}
        on_open_change={@on_drawer_change}
        on_open_change_target={@target}
        swipe={false}
      >
        <:trigger>Open source details</:trigger>
        <:title>{@inspector_title}</:title>
        <.details
          id={@id <> "-mobile"}
          source={@source}
          state={@state}
          message={@message}
          title={@inspector_title}
          on_retry={@on_retry}
          target={@target}
        >
          {render_slot(@inner_block, @id <> "-mobile")}
        </.details>
        <:close>
          <Button.button variant="secondary" data-close>Close source details</Button.button>
        </:close>
      </Drawer.drawer>
    </section>
    """
  end

  defp details(assigns) do
    ~H"""
    <Review.evidence_panel id={@id} title={(@source && @source.label) || @title} surface="work-plane">
      <Data.facts :if={@source}>
        <:item label="Source ID"><code class="jidoka-operator-meta">{@source.id}</code></:item>
        <:item :if={@source[:kind]} label="Type">{@source.kind}</:item>
        <:item :if={@source[:path]} label="Path">{@source.path}</:item>
      </Data.facts>
      <Feedback.workspace_state
        id={@id <> "-state"}
        state={if @source, do: @state, else: "empty"}
        title={if @source, do: state_title(@state), else: "No source selected"}
        description={if @source, do: @message, else: "Select a source to see its evidence."}
      >
        {render_slot(@inner_block)}
        <:actions :if={@source && @state == "error" && @on_retry}>
          <Button.button
            variant="secondary"
            phx-click={@on_retry}
            phx-target={@target}
            phx-value-id={@source.id}
          >
            Retry source
          </Button.button>
        </:actions>
      </Feedback.workspace_state>
    </Review.evidence_panel>
    """
  end

  defp state_title("loading"), do: "Loading source evidence"
  defp state_title("error"), do: "Could not load source evidence"
  defp state_title("ready"), do: nil
end
