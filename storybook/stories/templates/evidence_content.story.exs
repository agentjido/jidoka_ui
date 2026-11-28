defmodule JidokaUIStorybook.EvidenceContentStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc,
    do: "Review an agent message with sources and attachments. Inspect chart data or reply."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(form: to_form(%{"body" => ""}, as: :reply), reply: nil)
      |> allow_upload(:evidence, accept: ~w(.txt .csv), max_entries: 2)

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def handle_event("validate", %{"reply" => reply}, socket) do
    {:noreply, assign(socket, :form, to_form(reply, as: :reply))}
  end

  def handle_event("reply", %{"reply" => %{"body" => body}}, socket) do
    attachments =
      consume_uploaded_entries(socket, :evidence, fn _file, entry -> {:ok, entry.client_name} end)

    {:noreply,
     assign(socket,
       reply: {String.trim(body), attachments},
       form: to_form(%{"body" => ""}, as: :reply)
     )}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-preview queue-preview jidoka-stack">
      <UI.Layout.page_header
        title="Evidence thread"
        description="A sample package audit with source files and a coverage chart."
      />
      <UI.Activity.agent_identity
        name="Release agent"
        initials="RA"
        description="Checks repository health"
      >
        <:status><UI.Feedback.status_indicator state="ready" /></:status>
      </UI.Activity.agent_identity>
      <UI.Layout.split rail_label="Repository coverage">
        <UI.Content.message author="Release agent" time="09:14" datetime="09:14">
          The dependency scan found one package that needs review.
          <:sources>
            <UI.Content.citation href="#source-files">Dependency scan output</UI.Content.citation>
          </:sources>
          <:attachments>
            <UI.Content.attachments id="source-files">
              <:item name="audit.log" detail="Sample log">
                <UI.Content.copy_button
                  id="copy-audit"
                  text="[09:14] Review one package."
                  label="Copy log"
                />
              </:item>
            </UI.Content.attachments>
          </:attachments>
        </UI.Content.message>
        <UI.Content.message :if={@reply} author="You">
          {elem(@reply, 0)}
          <:attachments :if={elem(@reply, 1) != []}>
            <UI.Content.attachments>
              <:item :for={name <- elem(@reply, 1)} name={name} detail="Sample attachment" />
            </UI.Content.attachments>
          </:attachments>
        </UI.Content.message>
        <.form
          for={@form}
          id="evidence-reply"
          phx-change="validate"
          phx-submit="reply"
          class="jidoka-stack"
        >
          <UI.Content.file_input
            id="reply-files"
            label="Attach evidence"
            description="Select up to two plain text or CSV files."
            upload={@uploads.evidence}
          />
          <div :for={entry <- @uploads.evidence.entries} class="jidoka-summary-text">
            {entry.client_name} · {entry.progress}%
          </div>
          <UI.Content.composer field={@form[:body]} label="Reply">
            <:actions><UI.Button.button type="submit">Post sample reply</UI.Button.button></:actions>
          </UI.Content.composer>
        </.form>
        <:rail>
          <UI.Layout.panel title="Coverage" surface="well">
            <UI.Chart.line_chart
              title="Repositories scanned"
              value_heading="Repositories"
              points={[
                {"Monday", 3},
                {"Tuesday", 4},
                {"Wednesday", 5},
                {"Thursday", 4},
                {"Friday", 6}
              ]}
            />
          </UI.Layout.panel>
        </:rail>
      </UI.Layout.split>
    </section>
    """
  end
end
