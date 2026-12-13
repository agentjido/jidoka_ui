defmodule JidokaUIStorybook.ProgrammableBlocksStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Authoring, Blocks, Button, Theme}
  alias JidokaUIStorybook.Demo.{Appearance, BlockPreview}

  @dir Path.expand("../../examples/blocks", __DIR__)
  @external_resource Path.join(@dir, "candidate.json")
  @candidate File.read!(Path.join(@dir, "candidate.json"))
  @external_resource Path.join(@dir, "definition.ex")
  @dsl File.read!(Path.join(@dir, "definition.ex"))
  @heex JidokaUIStorybook.Demo.ManualBlocks.source("workspace")
  def doc,
    do:
      "Try seven compound controls. Data and actions are local fixtures. No posts leave this page."

  @impl true
  def mount(_, _, socket) do
    policy = Blocks.policy!(Map.keys(Blocks.catalog().components), Map.keys(Blocks.events()))
    {:ok, definition} = Authoring.from_json(policy, @candidate)
    {:ok, ^definition} = Authoring.validate(policy, Jidoka.UI.Examples.Workspace.definition())

    {:ok, doc} =
      Jido.Codec.encode(definition,
        codec: Jido.UI.Authoring.Codec,
        catalog: Jido.Catalog.new!([])
      )

    {:ok, ^definition} = Authoring.decode(policy, doc)

    {:ok,
     socket
     |> assign(
       heex: @heex,
       document: Jason.encode!(doc, pretty: true),
       json: @candidate,
       dsl: @dsl,
       schema: Jason.encode!(policy.schema, pretty: true)
     )
     |> BlockPreview.start(definition)}
  end

  @impl true
  defdelegate handle_event(event, params, socket), to: BlockPreview

  @impl true
  def render(assigns) do
    ~H"""
    <Theme.scope
      mode={if @dark, do: "dark", else: "light"}
      density={if @compact, do: "compact", else: "default"}
      custom={if @dark, do: Appearance.studio()}
      class="jidoka-lab"
    >
      <header>
        <p class="lab-kicker">Jidoka UI · Blocks v1</p>
        <h1>Decision workspace</h1>
        <p>Review evidence, edit a decision and discuss it. This example uses local data.</p>
      </header>
      <div class="jidoka-toolbar" role="group" aria-label="Themes and states">
        <Button.button variant="secondary" phx-click="compare">{if @compare,
          do: "Single preview",
          else: "Compare sources"}</Button.button>
        <Button.button variant="secondary" phx-click="density">{if @compact,
          do: "Default spacing",
          else: "Compact spacing"}</Button.button>
        <Button.button variant="secondary" phx-click="mode">{if @dark,
          do: "Standard light",
          else: "Studio dark"}</Button.button>
        <Button.button variant="secondary" phx-click="permission">{if @denied,
          do: "Allow actions",
          else: "Deny actions"}</Button.button>
        <Button.button variant="secondary" phx-click="failure">Fail next send</Button.button>
        <Button.button variant="secondary" phx-click="room">{if @second_room,
          do: "Open discussion",
          else: "Open notes"}</Button.button>
      </div>
      <output>Revision {@revision} · {@notice} · Saved source {@saved || "none"}</output>
      {BlockPreview.panels(assigns)}
      <details>
        <summary>Configuration and events</summary>
        <p>
          jidoka.ui.blocks/v1 · The previews share one local data set. Inspect, browse,
          edit, send and test a source here. Each action updates every preview.
          The saved definition contains bindings. Only this host supplies their values.
        </p>
      </details>
      <details :for={
        {name, source} <- [
          {"HEEx", @heex},
          {"Spark DSL", @dsl},
          {"JSON", @json},
          {"Saved definition", @document},
          {"Schema", @schema}
        ]
      }>
        <summary>{name}</summary><pre><code>{source}</code></pre>
      </details>
    </Theme.scope>
    """
  end
end
