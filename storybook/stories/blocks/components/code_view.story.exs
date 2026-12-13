defmodule JidokaUIStorybook.Components.CodeViewStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Content

  def doc,
    do:
      "C14. Line numbers, highlighted lines, a diff view with text marks, a wrap control, and copy. `on_wrap` receives `wrap`."

  @code """
  def publish(rc) do
    rc
    |> Release.sign(key: :release)
    |> Release.push()
  end\
  """

  @diff """
   def publish(rc) do
  -  Release.push(rc)
  +  rc |> Release.sign() |> Release.push()
   end\
  """

  @impl Phoenix.LiveView
  def mount(_params, _session, socket),
    do: {:ok, assign(socket, code: @code, diff: @diff, wrap: false)}

  @impl Phoenix.LiveView
  def handle_event("set_wrap", %{"wrap" => wrap}, socket),
    do: {:noreply, assign(socket, wrap: wrap == "true")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 1rem; padding: 1rem; max-width: 44rem;">
      <Content.code_view
        id="release-code"
        label="lib/release.ex"
        language="Elixir"
        start={12}
        highlight={[14]}
        wrap={@wrap}
        on_wrap="set_wrap"
        code={@code}
      />
      <Content.code_view
        id="release-diff"
        label="Agent change to lib/release.ex"
        diff
        code={@diff}
      />
    </div>
    """
  end
end
