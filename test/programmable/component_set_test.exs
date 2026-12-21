defmodule Jidoka.UI.ComponentSetTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]
  alias Jidoka.UI.ComponentSet
  alias Jidoka.UI.LiveView
  alias Jidoka.UI.{Surface, SurfaceCatalog.Basic}
  alias Jidoka.UITest.Fixtures

  defp render(opts) do
    definition =
      Jidoka.UI.define!(%{
        name: "case",
        catalog: Basic.catalog().id,
        root: "root",
        nodes: %{
          "root" => %{
            component: "stack",
            props: %{"gap" => opts[:gap] || "small"},
            children: ~w(title body facts choices alert actions)
          },
          "title" => %{
            component: "heading",
            props: %{"level" => opts[:level] || 2, "text" => "<Review>"}
          },
          "body" => %{component: "text", props: %{"text" => "Check this"}},
          "facts" => %{
            component: "key_value",
            props: %{"entries" => [%{"label" => "Key", "value" => "42"}]}
          },
          "choices" => %{
            component: "choice_group",
            props: %{
              "legend" => "Scope",
              "name" => "values[owner]",
              "options" => [%{"label" => "All", "value" => "all"}]
            }
          },
          "alert" => %{
            component: "notice",
            props: %{"tone" => opts[:tone] || "positive", "text" => "Ready"}
          },
          "actions" => %{component: "action_bar", children: ["inspect"]},
          "inspect" => %{
            component: "button",
            props: %{"label" => "Inspect"},
            events: %{"activate" => "inspect"}
          }
        },
        intents: %{"inspect" => %{capability: "ui.inspect"}}
      })

    region =
      definition
      |> Jidoka.UI.project!(%{}, status: opts[:status] || :ready)
      |> Jidoka.UI.instantiate!(owner: Fixtures.root_owner(), revision: 7)

    surface = Surface.compose!(opts[:id] || "one", region, [])

    render_component(&LiveView.surface/1,
      surface: surface,
      components: ComponentSet,
      target: "#host",
      theme_overrides: %{
        components: %{
          "button" => %{"class" => "sample", "phx-click" => "forged", "id" => "wrong"}
        }
      }
    )
  end

  test "all eight nodes preserve semantics, target and identity" do
    html = render([])

    for snippet <- [
          "jidoka-stack",
          "jidoka-toolbar",
          "&lt;Review&gt;",
          "Check this",
          "jidoka-facts",
          "<dt>Key</dt>",
          "42",
          "<legend>Scope</legend>",
          ~s(type="radio"),
          ~s(role="status"),
          ~s(aria-label="Actions"),
          "jidoka-button",
          "sample",
          ~s(phx-target="#host"),
          ~s(phx-value-region-revision="7"),
          ~s(data-risk="local")
        ] do
      assert html =~ snippet
    end

    assert length(Regex.scan(~r/phx-click="jido_ui.action"/, html)) == 1
    refute html =~ "values[owner]"
    refute html =~ "forged"
    assert html =~ ~s(name="one-case-choices-choice")
    assert render(id: "two") =~ ~s(name="two-case-choices-choice")
    assert render(tone: "danger") =~ ~s(role="alert")
    assert render(status: :busy) =~ "disabled"
    refute render(status: :busy) =~ "phx-click"
    for level <- 1..6, do: assert(render(level: level) =~ "<h#{level} ")
    for gap <- ~w(small medium large), do: assert(render(gap: gap) =~ ~s(data-gap="#{gap}"))
  end
end
