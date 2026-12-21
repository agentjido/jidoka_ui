if Code.ensure_loaded?(Easel.LiveView) do
  defmodule Jidoka.UI.FlowBuilder do
    @moduledoc """
    An optional, editable Flow board. Add Easel to the host and register the
    Jidoka UI hooks. Pass changes to Jidoka.UI.FlowBuilder.Graph.change/2
    after checking authorization in the host LiveView.
    """
    use Phoenix.Component

    alias Jidoka.UI.{Button, Field, Icon}
    alias Jidoka.UI.FlowBuilder.Graph
    alias Phoenix.LiveView.JS

    @ports %{"data" => 62, "needs" => 86, "result" => 74}
    @icons %{
      "step" => "tool",
      "subflow" => "tool",
      "map" => "source",
      "reduce" => "filter",
      "parallel" => "workflow",
      "choice" => "decision",
      "scope" => "artifact",
      "iterate" => "retry",
      "invoke" => "agent",
      "handoff" => "send",
      "timer" => "pause",
      "await" => "pause",
      "selection" => "pause"
    }

    @doc "Edit steps and their dependencies on an Easel canvas. The host owns the draft."
    attr(:graph, Graph, required: true, doc: "A draft with a unique board ID.")
    attr(:label, :string, default: "Flow builder")

    attr(:on_change, :string,
      required: true,
      doc: "Receives board, revision, op and the fields for the edit."
    )

    attr(:error, :string, default: nil)
    attr(:class, :any, default: nil)
    attr(:rest, :global)
    slot(:actions, doc: "Host actions such as undo and reset.")

    @spec board(map()) :: Phoenix.LiveView.Rendered.t()
    def board(assigns) do
      graph = assigns.graph
      {width, height} = Graph.size(graph)
      {card_width, card_height} = Graph.card_size()

      assigns =
        assign(assigns,
          id: graph.id,
          selected: Graph.node(graph, graph.selected),
          pending: Graph.node(graph, graph.pending),
          width: width,
          height: height,
          card_width: card_width,
          card_height: card_height,
          kinds: Enum.map(Graph.kinds(), &{String.capitalize(&1), &1})
        )

      ~H"""
      <section
        id={@id}
        aria-label={@label}
        class={["jidoka-flow", @class]}
        phx-hook="JidokaFlowBoard"
        data-event={@on_change}
        data-revision={@graph.revision}
        data-pending={@graph.pending}
        data-padding={Graph.padding()}
        {@rest}
      >
        <header class="jidoka-flow__bar">
          <strong><Icon.icon name="workflow" />{@label}</strong>
          <span class="jidoka-flow__count">{length(@graph.nodes)} {if length(@graph.nodes) == 1,
            do: "step",
            else: "steps"}</span>
          <div class="jidoka-flow__actions">{render_slot(@actions)}</div>
          <form phx-submit={@on_change}>
            <.context graph={@graph} op="add" />
            <Field.input
              id={@id <> "-kind"}
              name="kind"
              type="select"
              options={@kinds}
              aria-label="Step type"
            />
            <Button.button type="submit">
              <:start_icon><Icon.icon name="add" /></:start_icon>
              Add step
            </Button.button>
          </form>
        </header>
        <div class="jidoka-flow__body">
          <div class="jidoka-flow__view" tabindex="0" role="region" aria-label="Step connections">
            <div
              class="jidoka-flow__plane"
              style={"width:#{@width}px;height:#{@height}px;--step-width:#{@card_width}px;--step-height:#{@card_height}px"}
            >
              <%!-- Color the rendered pixels with the host palette, even when only CSS changes. --%>
              <svg aria-hidden="true" width="0" height="0" style="position:absolute">
                <filter id={@id <> "-ink"} color-interpolation-filters="sRGB">
                  <feFlood class="jidoka-flow__ink" />
                  <feComposite in2="SourceAlpha" operator="in" />
                </filter>
              </svg>
              <Easel.LiveView.canvas
                id={"#{@id}-links-#{@height}"}
                class="jidoka-flow__links"
                style={"filter:url(##{@id}-ink)"}
                width={@width}
                height={@height}
                ops={links(@graph)}
                aria-hidden="true"
              />
              <p :if={@graph.nodes == []}>Choose a type and add the first step.</p>
              <.step
                :for={node <- @graph.nodes}
                node={node}
                graph={@graph}
                pos={@graph.layout[node.id]}
                event={@on_change}
              />
            </div>
          </div>
          <.inspector :if={@selected} node={@selected} graph={@graph} event={@on_change} />
        </div>
        <footer class="jidoka-flow__footer">
          <span class="jidoka-flow__legend">Data</span>
          <span class="jidoka-flow__legend" data-dashed>Needs</span>
          <span role="status">
            <span :if={@error} class="jidoka-flow__error">{@error}</span>
            <span :if={@pending}>Connect {@pending.label} to Data or Needs.</span>
            <span :if={!@pending and !@error}>Drag a step or use the arrow keys. Select Result to connect steps.</span>
          </span>
          <Button.button
            :if={@pending}
            variant="secondary"
            phx-click={push(@graph, @on_change, "cancel")}
          >Cancel</Button.button>
        </footer>
      </section>
      """
    end

    defp context(assigns) do
      ~H"""
      <input type="hidden" name="board" value={@graph.id} />
      <input type="hidden" name="revision" value={@graph.revision} />
      <input type="hidden" name="op" value={@op} />
      """
    end

    defp step(assigns) do
      assigns = assign(assigns, icon: @icons[assigns.node.kind], ports: @ports)

      ~H"""
      <div
        id={"#{@graph.id}-step-#{@node.id}"}
        class="jidoka-flow__step"
        data-node={@node.id}
        data-kind={@node.kind}
        data-selected={to_string(@graph.selected == @node.id)}
        style={"left:#{@pos.x}px;top:#{@pos.y}px"}
      >
        <button
          type="button"
          class="jidoka-flow__handle"
          aria-pressed={to_string(@graph.selected == @node.id)}
          phx-click={push(@graph, @event, "select", %{node: @node.id})}
          title={@node.label}
        >
          <span class="jidoka-flow__symbol"><Icon.icon name={@icon} /></span>
          <span><b>{@node.label}</b><small>{String.capitalize(@node.kind)}</small></span>
        </button>
        <button
          :for={port <- ["data", "needs", "result"]}
          :if={has_port?(@node, port)}
          type="button"
          class="jidoka-flow__port"
          data-port={port}
          data-linked={to_string(linked?(@graph, @node, port))}
          aria-label={"#{String.capitalize(port)} · #{@node.label}"}
          aria-pressed={if port == "result", do: to_string(@graph.pending == @node.id)}
          style={"top:#{@ports[port]}px"}
          phx-click={
            push(@graph, @event, if(port == "result", do: "result", else: "connect"), %{
              node: @node.id,
              port: port
            })
          }
        >{String.capitalize(port)}</button>
      </div>
      """
    end

    defp inspector(assigns) do
      sources =
        Enum.filter(assigns.graph.nodes, &(&1.id != assigns.node.id and Graph.result?(&1)))

      assigns =
        assign(assigns,
          sources: sources,
          id: "#{assigns.graph.id}-edit-#{assigns.node.id}",
          options: Enum.map(sources, &{&1.label, &1.id})
        )

      ~H"""
      <form id={@id} class="jidoka-flow__inspector" aria-label="Step inspector" phx-submit={@event}>
        <.context graph={@graph} op="apply" />
        <input type="hidden" name="node" value={@node.id} />
        <strong>Inspector <small>{String.capitalize(@node.kind)}</small></strong>
        <Field.input
          id={@id <> "-label"}
          name="label"
          label="Step name"
          value={@node.label}
          required
          maxlength="64"
        />
        <Field.input
          :if={Graph.takes_data?(@node)}
          id={@id <> "-data"}
          type="select"
          name="data"
          label="Data source"
          prompt="Flow input"
          options={@options}
          value={@node.data}
        />
        <fieldset :if={@sources != []}>
          <legend>Needs</legend>
          <label :for={source <- @sources}>
            <input type="checkbox" name="needs[]" checked={source.id in @node.needs} value={source.id} />
            {source.label}
          </label>
        </fieldset>
        <div class="jidoka-flow__actions">
          <Button.button type="submit" variant="secondary">Apply</Button.button>
          <Button.button variant="quiet" phx-click={push(@graph, @event, "remove", %{node: @node.id})}>
            <:start_icon><Icon.icon name="delete" /></:start_icon>
            Remove
          </Button.button>
        </div>
      </form>
      """
    end

    defp push(graph, event, op, values \\ %{}) do
      JS.push(event,
        value: Map.merge(%{board: graph.id, revision: graph.revision, op: op}, values)
      )
    end

    defp has_port?(node, "data"), do: Graph.takes_data?(node)
    defp has_port?(node, "result"), do: Graph.result?(node)
    defp has_port?(_, _), do: true

    defp linked?(_, node, "data"), do: node.data != nil
    defp linked?(_, node, "needs"), do: node.needs != []

    defp linked?(graph, node, "result"),
      do: Enum.any?(graph.nodes, &(node.id == &1.data or node.id in &1.needs))

    defp links(graph) do
      {width, height} = Graph.size(graph)

      canvas =
        Easel.new(width, height)
        |> Easel.set_line_width(2)

      drawing =
        Enum.reduce(graph.nodes, canvas, fn node, acc ->
          target = graph.layout[node.id]
          acc = if node.data, do: wire(acc, graph.layout[node.data], target, "data"), else: acc
          Enum.reduce(node.needs, acc, &wire(&2, graph.layout[&1], target, "needs"))
        end)

      Easel.render(drawing).ops
    end

    defp wire(canvas, source, target, port) do
      {width, _} = Graph.card_size()
      x = source.x + width
      y = source.y + @ports["result"]
      tx = target.x - 8
      ty = target.y + @ports[port]

      canvas
      |> Easel.set_line_dash(if port == "needs", do: [5, 4], else: [])
      |> Easel.begin_path()
      |> Easel.move_to(x, y)
      |> route(x, y, tx, ty)
      |> Easel.stroke()
      |> Easel.set_line_dash([])
      |> Easel.begin_path()
      |> Easel.move_to(tx - 6, ty - 4)
      |> Easel.line_to(tx, ty)
      |> Easel.line_to(tx - 6, ty + 4)
      |> Easel.stroke()
    end

    defp route(canvas, x, y, tx, ty) when tx > x do
      bend = max(12, (tx - x) * 0.65)
      Easel.bezier_curve_to(canvas, x + bend, y, tx - bend, ty, tx, ty)
    end

    # Route back along the gap between rows, outside the step headers.
    defp route(canvas, x, y, tx, ty) do
      lane = if abs(y - ty) < 110, do: max(y, ty) + 46, else: (y + ty) / 2 - 20

      canvas
      |> Easel.bezier_curve_to(x + 24, y, x + 24, lane, x, lane)
      |> Easel.line_to(tx, lane)
      |> Easel.bezier_curve_to(tx - 16, lane, tx - 16, ty, tx, ty)
    end
  end
end
