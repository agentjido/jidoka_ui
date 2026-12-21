defmodule Jidoka.UI.Files do
  @moduledoc """
  File and workspace trees (C7, W1).

  `file_tree/1` wraps the headless tree. It adds a selected path, type-ahead
  to the next item that starts with the typed letters, and a text mark on
  files that an agent changed.
  """
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Tree

  @changes %{
    "added" => "Added by agent",
    "modified" => "Changed by agent",
    "deleted" => "Deleted by agent"
  }

  @doc """
  Renders a file tree.

  Each node is a map with `label` and `value`, and optionally `children`,
  `has_children` (lazy loading), `kind` (`"folder"` or `"file"`), and `change`
  (`"added"`, `"modified"`, or `"deleted"`). Answer `on_load_children` by
  pushing `tree:<id>:children`. `selected_path` lists the labels from the
  root to the selected node.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:nodes, :list, required: true)
  attr(:selected, :string, default: nil)
  attr(:expanded, :any, default: [])
  attr(:selected_path, :list, default: [])

  attr(:on_select, :string,
    default: nil,
    doc: "Sends the selected node IDs in the `values` list."
  )

  attr(:on_load_children, :string,
    default: nil,
    doc: "Requests children for the node identified by `value`."
  )

  attr(:on_expand, :string, default: nil, doc: "Sends the expanded node ID as `value`.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec file_tree(map()) :: Phoenix.LiveView.Rendered.t()
  def file_tree(assigns) do
    assigns = assign(assigns, :changes, @changes)

    ~H"""
    <div class={["jidoka-file-tree", @class]} {@rest}>
      <nav
        :if={@selected_path != []}
        aria-label={"#{@label} selected path"}
        class="jidoka-file-tree__path"
      >
        <ol>
          <li :for={{part, index} <- Enum.with_index(@selected_path)}>
            <span aria-current={index == length(@selected_path) - 1 && "location"}>{part}</span>
          </li>
        </ol>
      </nav>
      <div id={@id <> "-typeahead"} phx-hook="JidokaTypeahead" data-item="[role=treeitem]">
        <Tree.tree
          id={@id}
          nodes={@nodes}
          aria_label={@label}
          selected={List.wrap(@selected)}
          expanded={@expanded}
          select_on_click
          on_select={@on_select}
          on_expand={@on_expand}
          on_load_children={@on_load_children}
          class="jidoka-tree"
        >
          <:expand_icon><span class="jidoka-tree__chevron" aria-hidden="true"></span></:expand_icon>
          <:loader><span class="jidoka-button__spinner" aria-label="Loading"></span></:loader>
          <:node :let={state}>
            <Jidoka.UI.Icon.icon name={node_icon(state)} />
            <span class="jidoka-file-tree__name" data-change={state.node[:change]}>
              {state.node.label}
            </span>
            <span :if={state.node[:change]} class="jidoka-file-tree__change">
              {@changes[state.node.change]}
            </span>
          </:node>
        </Tree.tree>
      </div>
    </div>
    """
  end

  defp node_icon(%{node: %{kind: "file"}}), do: "file"
  defp node_icon(%{has_children: true}), do: "workflow"
  defp node_icon(_state), do: "file"

  @doc false
  @spec changes() :: %{String.t() => String.t()}
  def changes, do: @changes
end
