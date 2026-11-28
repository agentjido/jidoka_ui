defmodule JidokaUIStorybook.DeclarativeFormStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias JidokaUIStorybook.Demo.ReleaseTask
  alias MishkaGervaz.Form.Web.Live, as: Form

  def doc, do: "An Ash form with Gervaz fields and Jidoka UI layout and controls."
  def extra_sources, do: ["../../lib/demo/release_task.ex", "../../lib/demo/gervaz.ex"]

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, assign(socket, :saved_title, nil)}

  @impl Phoenix.LiveView
  def handle_info({:form_saved, :create, task}, socket) do
    {:noreply, assign(socket, :saved_title, task.title)}
  end

  def handle_info(_message, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview queue-preview jidoka-stack" aria-label="Declarative form example">
      <UI.Layout.page_header
        title="Add a release task"
        description="This example saves to Storybook's in-memory resource."
      />
      <.live_component
        module={Form}
        id="release-task-form"
        resource={ReleaseTask}
        current_user={nil}
        submit={:external}
      >
        <:body :let={form}>
          <UI.Layout.panel id="task-details" title="Task details">
            <div class="jidoka-stack">
              <Form.group form={form} name={:task} />
              <UI.Layout.toolbar>
                <UI.Button.button type="submit" phx-disable-with="Saving…">Add sample task</UI.Button.button>
              </UI.Layout.toolbar>
            </div>
          </UI.Layout.panel>
        </:body>
      </.live_component>
      <UI.Feedback.alert :if={@saved_title} id="sample-task-saved" tone="success" urgency="polite">
        Saved {@saved_title}.
      </UI.Feedback.alert>
    </section>
    """
  end
end
