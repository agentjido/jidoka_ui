defmodule Jidoka.UI.Files do
  @moduledoc """
  File and workspace trees (C7, W1).

  `file_tree/1` wraps the headless tree. It adds a selected path, type-ahead
  to the next item that starts with the typed letters, a badge for common file
  types, and a text mark on files that an agent changed.
  """
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Tree

  @changes %{
    "added" => "Added by agent",
    "modified" => "Changed by agent",
    "deleted" => "Deleted by agent"
  }

  # Extension => {badge text, categorical color}. Other files use the file icon.
  @file_types %{
    ".ex" => {"EX", 6},
    ".exs" => {"XS", 6},
    ".heex" => {"HX", 2},
    ".eex" => {"EE", 2},
    ".html" => {"<>", 2},
    ".css" => {"#", 1},
    ".js" => {"JS", 5},
    ".mjs" => {"JS", 5},
    ".jsx" => {"JS", 5},
    ".ts" => {"TS", 1},
    ".tsx" => {"TS", 1},
    ".json" => {"{}", 5},
    ".yml" => {"YM", 4},
    ".yaml" => {"YM", 4},
    ".md" => {"MD", 3},
    ".sql" => {"SQ", 3},
    ".sh" => {"SH", 8},
    ".py" => {"PY", 1},
    ".rb" => {"RB", 7},
    ".rs" => {"RS", 2},
    ".go" => {"GO", 1}
  }

  @doc """
  Renders a file tree.

  Each node is a map with `label` and `value`, and optionally `children`,
  `has_children` (lazy loading), `kind` (`"folder"` or `"file"`), and `change`
  (`"added"`, `"modified"`, or `"deleted"`). A file's badge comes from the
  extension in its `label`. Answer `on_load_children` by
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
            <.node_mark folder={folder?(state)} type={file_type(state.node.label)} />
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

  attr(:folder, :boolean, required: true)
  attr(:type, :any, required: true)

  defp node_mark(%{folder: true} = assigns), do: ~H|<Jidoka.UI.Icon.icon name="folder" />|
  defp node_mark(%{type: nil} = assigns), do: ~H|<Jidoka.UI.Icon.icon name="file" />|

  # The file name already gives the type, so the badge is decorative.
  defp node_mark(%{type: {text, color}} = assigns) do
    assigns = assign(assigns, text: text, color: color)

    ~H"""
    <span
      class="jidoka-file-tree__type"
      style={"--jidoka-file-type: var(--jidoka-data-cat-#{@color})"}
      aria-hidden="true"
    >{@text}</span>
    """
  end

  defp folder?(%{node: %{kind: "file"}}), do: false
  defp folder?(%{node: %{kind: "folder"}}), do: true
  defp folder?(state), do: state.has_children

  defp file_type(label), do: @file_types[label |> Path.extname() |> String.downcase()]

  @doc false
  @spec changes() :: %{String.t() => String.t()}
  def changes, do: @changes
end
