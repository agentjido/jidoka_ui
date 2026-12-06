defmodule JidokaUIStorybook.Components.CommandScopesStory do
  use PhoenixStorybook.Story, :example

  def doc,
    do:
      "C8. Scopes narrow the search. Recent items come first. A nested command shows an arrow and the host opens its children with `parent`. Each item can show its shortcut."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="padding: 1rem;">
      <Jidoka.UI.Command.palette
        id="agent-commands"
        on_select="run_command"
        shortcut
        scopes={[{"All", "all"}, {"Agents", "agents"}, {"Runs", "runs"}]}
        scope="all"
        on_scope="set_scope"
      >
        <:action value="open-run-42" label="Open run 42" recent />
        <:action value="new-agent" label="New agent" group="Agents" keys="N A" />
        <:action value="switch-model" label="Switch model" group="Agents" nested />
        <:action value="stop-all" label="Stop all runs" group="Runs" keys="Shift S" />
      </Jidoka.UI.Command.palette>
    </div>
    """
  end
end
