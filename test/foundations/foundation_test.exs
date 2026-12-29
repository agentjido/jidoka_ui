defmodule Jidoka.UI.FoundationTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  alias Jidoka.UI.Tokens.{Color, Source, Stylesheet, Vision}
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @root Path.expand("../..", __DIR__)
  setup_all do: %{css: Stylesheet.read(Path.join(@root, "priv/static/jidoka_ui.css"))}

  test "F1: the generated token outputs match the source" do
    source = Source.load(Path.join(@root, "priv/tokens/source.json"))

    for {path, content} <- Source.outputs(source, @root) do
      assert File.read!(path) == content, "#{path} is out of date. Run mix jidoka_ui.tokens."
    end

    json = Jason.decode!(File.read!(Path.join(@root, "priv/static/jidoka_ui/tokens.json")))
    assert json["palettes"]["high-contrast"]["dark"]["--jidoka-focus"] == "#ffd33d"
    assert json["palettes"]["colorblind"]["light"]["--jidoka-success"] == "#0a5ec2"
  end

  test "F1: the component stylesheet has no color token blocks" do
    own = File.read!(Path.join(@root, "priv/static/jidoka_ui.css"))
    refute own =~ ~s(.jidoka-ui[data-jidoka-palette="ocean"] {)
    refute own =~ "--jidoka-canvas:"
    assert own =~ ~s(@import "./jidoka_ui/tokens.css";)
  end

  test "use shared spacing for single gaps that match the scale" do
    scale =
      for %{"name" => "--jidoka-space-" <> _, "value" => value} <- Source.load()["tokens"],
          do: value

    for path <- ~w(priv/static/jidoka_ui.css storybook/priv/static/preview/library.css) do
      css = File.read!(Path.join(@root, path))

      for [_, gap] <- Regex.scan(~r/(?:^|[;{])\s*gap:\s*([^;}]*)/m, css) do
        refute String.trim(gap) in scale, "Use the spacing token for #{gap} in #{path}"
      end
    end
  end

  test "F2–F6: scale, motion, size, type, and focus tokens exist", %{css: css} do
    for step <- [2, 4, 6, 8, 12, 16, 24, 32], do: assert(css =~ "--jidoka-space-#{step}:")

    for name <-
          ~w(duration-instant duration-fast duration-medium ease-standard ease-enter ease-exit),
        do: assert(css =~ "--jidoka-#{name}:")

    for size <- [12, 16, 20, 24, 32], do: assert(css =~ "--jidoka-size-#{size}:")

    for name <-
          ~w(type-caption type-display numeric-features id-features focus-width focus-offset focus-inset),
        do: assert(css =~ "--jidoka-#{name}:")

    assert css =~ "--jidoka-space: var(--jidoka-space-16);"
    assert css =~ "@media (prefers-reduced-motion: reduce)"
    assert css =~ "outline-offset: var(--jidoka-focus-inset);"
  end

  test "R7 fix: table cells include padding in the row height", %{css: css} do
    assert css =~
             ~r/\.jidoka-table :is\(th, td\) \{\s*box-sizing: border-box;\s*block-size: var\(--jidoka-row-height\);/
  end

  test "the toast viewport keeps both margins without a host CSS reset", %{css: css} do
    assert css =~ ~r/\.chelekom-toast__viewport \{\s*margin: 0; padding: 0;/
  end

  test "F7: the container responds to its own width", %{css: css} do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Layout.container id="chat-panel">
        <p data-jidoka-narrow="only">Narrow</p>
      </UI.Layout.container>
      """)

    assert html =~ ~s(class="jidoka-container)
    assert css =~ "container: jidoka / inline-size;"
    assert css =~ "@container jidoka (max-width: 30rem)"
  end

  test "F8: the surface ramp has four levels that keep text contrast", %{css: css} do
    tokens = Stylesheet.tokens(css)

    for palette <- Stylesheet.palettes(), mode <- [:light, :dark], level <- 1..4 do
      bg = Stylesheet.resolve(tokens, palette, "--jidoka-surface-#{level}", mode)
      text = Stylesheet.resolve(tokens, palette, "--jidoka-text", mode)
      assert Color.contrast(text, bg) >= 4.5
    end
  end

  test "F9: every icon name has a mask token and renders with an accessible name only when labeled",
       %{css: css} do
    for name <- UI.Icon.kinds() ++ UI.Icon.actions(), do: assert(css =~ "--jidoka-icon-#{name}:")

    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Icon.icon name="tool" />
      <UI.Icon.icon name="stop" size="20" label="Stop the run" />
      """)

    assert html =~ ~s(data-icon="tool")
    assert html =~ ~s(aria-hidden="true")
    assert html =~ ~s(role="img" aria-label="Stop the run")
    assert html =~ ~s(data-jidoka-size="20")
  end

  test "F10: categorical colors pass 3:1 and stay distinct for color vision deficiency", %{
    css: css
  } do
    tokens = Stylesheet.tokens(css)

    for mode <- [:light, :dark] do
      colors =
        for n <- 1..8, do: Stylesheet.resolve(tokens, "standard", "--jidoka-data-cat-#{n}", mode)

      plane = Stylesheet.resolve(tokens, "standard", "--jidoka-work-plane", mode)

      for c <- colors, do: assert(Color.contrast(c, plane) >= 3.0)

      for kind <- Vision.kinds(), [a, b] <- Enum.chunk_every(colors, 2, 1, :discard) do
        assert Vision.delta_e(a, b, kind) >= 15,
               "adjacent categories too close for #{kind} in #{mode}"
      end

      first_four = Enum.take(colors, 4)

      for kind <- Vision.kinds(),
          {a, i} <- Enum.with_index(first_four),
          {b, j} <- Enum.with_index(first_four),
          i < j do
        assert Vision.delta_e(a, b, kind) >= 10,
               "categories #{i + 1} and #{j + 1} too close for #{kind} in #{mode}"
      end
    end
  end

  test "F10: charts accept a series color" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Chart.distribution_chart title="Tokens">
        <:segment label="Planner" value={2} series={1} />
      </UI.Chart.distribution_chart>
      <UI.Chart.line_chart title="Cost" series={3} points={[{"a", 1}, {"b", 2}]} />
      <UI.Chart.bar_chart title="Runs" series={2} values={[{"a", 1}]} />
      """)

    assert html =~ ~s(data-series="1")
    assert html =~ ~s(data-series="3")
    assert html =~ ~s(data-series="2")
  end
end
