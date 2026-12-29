defmodule Jidoka.UITest.LiveComponents do
  alias Jidoka.UI.LiveView.Components.Basic, as: BasicComponents
  alias Jidoka.UITest.Fixtures

  @behaviour Jidoka.UI.LiveView.ComponentSet

  @impl true
  def catalog, do: Fixtures.catalog()

  @impl true
  def render(assigns), do: BasicComponents.render(assigns)
end

defmodule Jidoka.UI.RenderingTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias Jidoka.UI.LiveView
  alias Jidoka.UI.Renderer.Text
  alias Jidoka.UITest.Fixtures

  test "the text renderer consumes a complete Surface" do
    assert {:ok, text} = Text.render(Fixtures.surface(), catalog: Fixtures.catalog())
    assert text =~ "Agent workspace"
    assert text =~ "Research agent: Ready"
  end

  test "the LiveView renderer keeps Region revision routing data" do
    html =
      render_component(&LiveView.surface/1,
        surface: Fixtures.surface(),
        components: Jidoka.UITest.LiveComponents
      )

    assert html =~ ~s(data-jido-surface="agent-workspace")
    assert html =~ ~s(data-jido-region="worker")
    assert html =~ ~s(data-jido-agent-id="worker-1")
    assert html =~ ~s(phx-value-region-revision="3")
    refute html =~ "surface-revision"
  end

  test "a DaisyUI Theme adds classes without changing component markup" do
    html =
      render_component(&LiveView.surface/1,
        surface: Fixtures.surface(),
        components: Jidoka.UITest.LiveComponents,
        theme: {Jidoka.UI.LiveView.Theme.DaisyUI, name: "cupcake"}
      )

    assert html =~ ~s(data-theme="cupcake")
    assert html =~ ~s(class="btn btn-primary")
    assert html =~ ~s(class="alert alert-success")
    assert html =~ ~s(phx-value-region-revision="7")
  end

  test "local Theme overrides extend the global Theme without changing routing" do
    html =
      render_component(&LiveView.surface/1,
        surface: Fixtures.surface(),
        components: Jidoka.UITest.LiveComponents,
        theme: {Jidoka.UI.LiveView.Theme.DaisyUI, name: "cupcake"},
        theme_overrides: %{
          surface: %{"class" => "compact"},
          regions: %{"worker" => %{"class" => "worker-region"}},
          components: %{"button" => %{"class" => "tracked-action"}},
          nodes: %{
            "workspace" => %{
              "continue" => %{
                "class" => "primary-action",
                "id" => "unsafe-id",
                "phx-click" => "unsafe-event"
              }
            }
          }
        }
      )

    assert html =~ ~s(class="jido-ui compact")
    assert html =~ ~s(class="jido-region worker-region")
    assert html =~ ~s(class="btn btn-primary tracked-action primary-action")
    refute html =~ ~s(id="unsafe-id")
    refute html =~ ~s(phx-click="unsafe-event")
    assert html =~ ~s(phx-click="jido_ui.action")
  end
end

# The global LiveView config is application env, which every render reads. Keep
# the one test that sets it out of the async modules.
defmodule Jidoka.UI.RenderingConfigTest do
  use ExUnit.Case, async: false

  import Phoenix.LiveViewTest

  alias Jidoka.UI.LiveView
  alias Jidoka.UITest.Fixtures

  setup do
    original = Application.get_env(:jidoka_ui, Jidoka.UI.LiveView)

    on_exit(fn ->
      if original do
        Application.put_env(:jidoka_ui, Jidoka.UI.LiveView, original)
      else
        Application.delete_env(:jidoka_ui, Jidoka.UI.LiveView)
      end
    end)

    :ok
  end

  test "application configuration provides the global ComponentSet and Theme" do
    Application.put_env(:jidoka_ui, Jidoka.UI.LiveView,
      components: Jidoka.UITest.LiveComponents,
      theme: {Jidoka.UI.LiveView.Theme.DaisyUI, name: "cupcake"}
    )

    html =
      render_component(&LiveView.surface/1,
        surface: Fixtures.surface()
      )

    assert html =~ ~s(data-theme="cupcake")
    assert html =~ ~s(class="btn btn-primary")
  end
end
