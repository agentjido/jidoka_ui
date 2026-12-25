defmodule JidokaUIStorybook.Components.FileTreeStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "C7 and W1. A lazy-loading file tree with the selected path and type-ahead. Files that an agent changed have a text mark. Answer `on_load_children` by pushing `tree:<id>:children`."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="padding: 1rem; max-width: 26rem;">
      <Jidoka.UI.Files.file_tree
        id="workspace-files"
        label="Workspace files"
        selected="lib/release.ex"
        expanded={["lib", "lib/release_web"]}
        selected_path={["workspace", "lib", "release.ex"]}
        on_select="open_file"
        on_load_children="load_folder"
        nodes={[
          %{
            label: "lib",
            value: "lib",
            children: [
              %{label: "release.ex", value: "lib/release.ex", kind: "file", change: "modified"},
              %{
                label: "release_web",
                value: "lib/release_web",
                children: [
                  %{label: "page.html.heex", value: "lib/release_web/page", kind: "file"},
                  %{label: "app.css", value: "lib/release_web/css", kind: "file"},
                  %{label: "app.js", value: "lib/release_web/js", kind: "file"}
                ]
              },
              %{label: "notes.ex", value: "lib/notes.ex", kind: "file", change: "added"},
              %{label: "legacy.ex", value: "lib/legacy.ex", kind: "file", change: "deleted"}
            ]
          },
          %{label: "deps", value: "deps", has_children: true},
          %{label: "mix.exs", value: "mix.exs", kind: "file"},
          %{label: "README.md", value: "README.md", kind: "file"},
          %{label: "LICENSE", value: "LICENSE", kind: "file"}
        ]}
      />
    </div>
    """
  end
end
