defmodule JidokaUIStorybook.DeclarativeTableStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias JidokaUIStorybook.Demo.ReleaseTask

  def doc,
    do: "A live Ash table with columns, filtering, sorting, and an action declared in Gervaz."

  def extra_sources do
    [
      "../../lib/demo/release_task.ex",
      "../../lib/demo/release_table.ex",
      "../../lib/demo/gervaz.ex"
    ]
  end

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :selected_title, nil)}
  end

  @impl Phoenix.LiveView
  def handle_info({:row_action, "inspect_task", %{"id" => id}}, socket) do
    case Ash.get(ReleaseTask, id) do
      {:ok, task} -> {:noreply, assign(socket, :selected_title, task.title)}
      {:error, _reason} -> {:noreply, assign(socket, :selected_title, nil)}
    end
  end

  def handle_info(_message, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview queue-preview jidoka-stack" aria-label="Declarative table example">
      <UI.Layout.page_header
        title="Release tasks"
        description="Filter by task name, change the sort order, or inspect a task."
      >
        <:actions>
          <UI.Navigation.link href="/storybook/templates/declarative_form" variant="secondary">Add a task</UI.Navigation.link>
        </:actions>
      </UI.Layout.page_header>

      <.live_component
        module={MishkaGervaz.Table.Web.Live}
        id="release-task-table"
        resource={ReleaseTask}
        current_user={nil}
      />

      <div aria-live="polite">
        <p :if={@selected_title} class="queue-preview__summary">Selected task: {@selected_title}</p>
      </div>
    </section>
    """
  end
end
