defmodule JidokaUIStorybook.ProgrammableStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Authoring, Button, ComponentSet, Theme}
  alias JidokaUIStorybook.Demo.{Appearance, ManualReview, ReviewSurface}
  alias Jido.UI.{Interaction, Surface}
  alias Jido.UI.Catalog.Basic

  @files (for {key, path} <- [
                {"HEEx", "lib/demo/manual_review.ex"},
                {"Spark DSL", "lib/demo/review_surface.ex"},
                {"JSON", "priv/fixtures/review.json"}
              ],
              into: %{} do
            source = Path.expand("../" <> path, __DIR__)
            @external_resource source
            {key, File.read!(source)}
          end)
  @states ~w(ready pending success denied error long RTL)
  @owner Jido.Agent.Address.new!(namespace: "storybook/ui", id: "reviewer")
  def doc,
    do:
      "Compare eight basic controls. Inspect sends one local signal. The radio buttons only change this preview."

  @impl true
  def mount(_, _, socket) do
    policy =
      Authoring.new!(Basic,
        components: Map.keys(Basic.catalog().components),
        bindings: %{
          {"heading", ["text"]} => ["/title"],
          {"notice", ["text"]} => ["/message"],
          {"notice", ["tone"]} => ["/tone"]
        },
        events: %{{"button", "activate"} => "ui.inspect"}
      )

    {:ok, d} = Authoring.validate(policy, ReviewSurface.definition())
    {:ok, ^d} = Authoring.from_json(policy, @files["JSON"])

    socket =
      assign(socket,
        definition: d,
        revision: 1,
        count: 0,
        choices: %{},
        state: "ready",
        trace: "No events yet.",
        mode: "light",
        density: "default",
        custom: nil,
        files: Map.put(@files, "Schema", Jason.encode!(policy.schema, pretty: true))
      )

    {:ok, refresh(socket)}
  end

  defp refresh(socket) do
    s = socket.assigns

    {message, tone} =
      case s.state do
        "pending" -> {"Checking evidence…", "info"}
        "error" -> {"Evidence is unavailable. Try again.", "danger"}
        "denied" -> {"You do not have access.", "danger"}
        "success" -> {"Evidence checked.", "success"}
        _ -> {"Two files ready.", "info"}
      end

    title =
      case s.state do
        "long" -> "Review " <> String.duplicate("DecisionLog", 8)
        "RTL" -> "مراجعة قرار الفريق"
        _ -> "Release review"
      end

    data = %{"title" => title, "message" => message, "tone" => tone}
    busy = s.state in ["pending", "denied"]

    views =
      for id <- ~w(manual spark json), into: %{} do
        region =
          s.definition
          |> Jido.UI.project!(data,
            metadata: %{"choices" => %{"choices" => s.choices[id]}},
            status: if(busy, do: :busy, else: :ready)
          )
          |> Jido.UI.instantiate!(id: "review", owner: @owner, revision: s.revision)

        {id, Surface.compose!(id, region, [])}
      end

    assign(socket, data: data, views: views, busy: busy)
  end

  @impl true
  def handle_event("choose", %{"_target" => [key]} = params, socket) do
    id =
      %{
        "json-review-choices-scope" => "json",
        "spark-review-choices-scope" => "spark",
        "manual-scope" => "manual"
      }[key]

    if id && params[key] in ["all", "summary"] && !socket.assigns.busy do
      {:noreply, socket |> update(:choices, &Map.put(&1, id, params[key])) |> refresh()}
    else
      {:noreply, socket}
    end
  end

  def handle_event("inspect", %{"revision" => rev}, socket), do: route(socket, "manual", rev)
  def handle_event("stale", _, socket), do: route(socket, "json", socket.assigns.revision - 1)
  def handle_event("jido_ui.action", params, socket), do: dispatch(socket, params)

  def handle_event("state", %{"state" => state}, socket) when state in @states do
    {:noreply, socket |> assign(state: state, revision: socket.assigns.revision + 1) |> refresh()}
  end

  def handle_event("mode", _, socket),
    do:
      {:noreply,
       assign(socket, :mode, if(socket.assigns.mode == "light", do: "dark", else: "light"))}

  def handle_event("custom", _, socket),
    do:
      {:noreply,
       assign(socket, :custom, if(socket.assigns.custom, do: nil, else: Appearance.studio()))}

  def handle_event("density", _, socket),
    do:
      {:noreply,
       assign(
         socket,
         :density,
         if(socket.assigns.density == "compact", do: "default", else: "compact")
       )}

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp route(socket, id, revision),
    do:
      dispatch(socket, %{
        "surface_id" => id,
        "region_id" => "review",
        "region_revision" => revision,
        "action_id" => "inspect"
      })

  defp dispatch(socket, params) do
    s = socket.assigns

    with false <- s.busy,
         {:ok, i} <- Interaction.from_params(params),
         %Surface{} = view <- s.views[i.surface_id],
         {:ok, @owner, %Jido.Signal{type: "ui.inspect"}} <- Interaction.route(i, view) do
      {:noreply,
       socket
       |> assign(
         count: s.count + 1,
         revision: s.revision + 1,
         trace: "#{i.surface_id} · ui.inspect → reviewer",
         state: "success"
       )
       |> refresh()}
    else
      {:error, %{code: :stale_region}} ->
        {:noreply, assign(socket, :trace, "Stale revision rejected.")}

      _ ->
        {:noreply, assign(socket, :trace, "Action denied.")}
    end
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, states: @states)

    ~H"""
    <Theme.scope mode={@mode} custom={@custom} density={@density} class="jidoka-lab">
      <header>
        <p class="lab-kicker">Jido UI · Basic v1</p>
        <h1>One screen, three sources</h1>
        <p>Compare the same eight controls. The host supplies the case and handles Inspect.</p>
      </header>
      <div class="jidoka-toolbar" role="group" aria-label="Themes">
        <Button.button variant="secondary" phx-click="mode">{if @mode == "light",
          do: "Dark",
          else: "Light"} mode</Button.button>
        <Button.button variant="secondary" phx-click="density">{if @density == "compact",
          do: "Default",
          else: "Compact"} spacing</Button.button>
        <Button.button variant="secondary" phx-click="custom">{if @custom,
          do: "Standard preset",
          else: "Studio theme"}</Button.button>
      </div>
      <div class="jidoka-toolbar" role="group" aria-label="States">
        <Button.button
          :for={state <- @states}
          variant="filter"
          aria-pressed={to_string(@state == state)}
          phx-click="state"
          phx-value-state={state}
        >{state}</Button.button>
      </div>
      <div class="lab-compare" dir={if @state == "RTL", do: "rtl", else: "ltr"}>
        <section
          :for={{id, label} <- [{"manual", "HEEx"}, {"spark", "Spark DSL"}, {"json", "JSON"}]}
          class="lab-panel"
          id={"panel-"<>id}
          aria-label={label}
        >
          <p class="lab-kicker">{label}</p>
          <form id={"choice-" <> id} phx-change="choose">
            <ManualReview.panel
              :if={id == "manual"}
              selected={@choices[id]}
              data={@data}
              busy={@busy}
              revision={@revision}
            />
            <Jido.UI.LiveView.surface
              :if={id != "manual"}
              surface={@views[id]}
              components={ComponentSet}
            />
          </form>
        </section>
      </div>
      <div class="jidoka-toolbar">
        <Button.button variant="secondary" phx-click="stale">Replay old action</Button.button>
        <output id="event-trace">Revision {@revision} · Accepted {@count} · {@trace}</output>
      </div>
      <details>
        <summary>Configuration and events</summary>
        <p>
          jido.ui.basic/v1 · {@definition.name} · {@mode} · {@density}. Bind the title, message and tone. The only permitted action is ui.inspect. Each preview has its own radio group. This example does not save a choice or grant access.
        </p>
      </details>
      <details :for={label <- ["HEEx", "Spark DSL", "JSON", "Schema"]}>
        <summary>{label}</summary>
        <pre><code>{@files[label]}</code></pre>
      </details>
    </Theme.scope>
    """
  end
end
