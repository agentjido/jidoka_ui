defmodule Jidoka.UI.ThemeTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  alias Jidoka.UI.Theme
  alias Jidoka.UI.Tokens.Color
  alias Jidoka.UI.Tokens.{Contrast, Source, Stylesheet}

  test "every shipped palette has a unique name and a complete contrast report" do
    names = Source.load()["palettes"]

    assert names ==
             ~w(mineral slate slate-graphite paper standard ocean forest amethyst ember rosewood plum high-contrast colorblind)

    assert names == Enum.uniq(names)
    assert names == Stylesheet.palettes()
    assert length(Contrast.check()) == 2 * length(names) * length(Contrast.pairs())
    broken = update_in(Stylesheet.tokens(), ["plum"], &Map.delete(&1, "--jidoka-focus"))
    assert_raise ArgumentError, ~r/plum.*focus/, fn -> Contrast.check(broken) end
  end

  test "the default scope and unconfigured CSS use Mineral, with Standard still available" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Theme.scope>Automatic</Theme.scope>
      <Theme.scope palette="standard">Original</Theme.scope>
      """)

    assert html =~ ~s(data-jidoka-palette="mineral")
    assert html =~ ~s(data-jidoka-palette="standard")
    assert Theme.colors("standard", "light")["accent"] == "#0856af"
    assert Theme.colors("mineral", "light")["accent"] == "#285f53"
    assert Theme.colors("mineral", "dark")["accent"] == "#91d3b8"

    css = File.read!(Source.paths().css)
    [base | _] = Stylesheet.rules(css)
    {selector, declarations} = base
    assert Stylesheet.classify(selector) == :base
    tokens = Map.new(Stylesheet.declarations(declarations))
    assert tokens["--jidoka-accent"] == "light-dark(#285f53, #91d3b8)"
    assert tokens["--jidoka-control-height"] == "1.875rem"
    assert tokens["--jidoka-radius"] == "0.375rem"
    assert tokens["--jidoka-row-height"] == "2.125rem"
  end

  test "Slate Graphite preserves light Slate and separates dark surfaces" do
    palettes = Source.load() |> Source.resolve()
    graphite = Map.fetch!(palettes, "slate-graphite")
    slate = Map.fetch!(palettes, "slate")

    # These aliases always describe dark mode, even in the light export.
    aliases = ~w(--jidoka-accent-dark --jidoka-ring-dark)
    assert Map.drop(graphite["light"], aliases) == Map.drop(slate["light"], aliases)
    assert slate["dark"]["--jidoka-floating"] == "#16212d"

    assert %{
             "--jidoka-header" => "#0e1217",
             "--jidoka-canvas" => "#151b22",
             "--jidoka-work-plane" => "#1b222a",
             "--jidoka-floating" => "#222931",
             "--jidoka-well" => "#2b343e",
             "--jidoka-accent" => "#5795ff",
             "--jidoka-data-seq-5" => "#5795ff",
             "--jidoka-accent-ink" => "#88b7ff",
             "--jidoka-focus" => "#88b7ff"
           } = graphite["dark"]

    assert Theme.palette_label("slate-graphite") == "Slate Graphite"
    assert Theme.palette_label("high-contrast") == "High contrast"
    assert Theme.colors("slate-graphite", "light") == Theme.colors("slate", "light")
  end

  test "typography defaults to the standard body size and is independent of density" do
    assigns = %{}

    default =
      rendered_to_string(~H"""
      <Theme.scope>Default</Theme.scope>
      """)

    assert default =~ ~s(data-jidoka-typography="default")

    for typography <- ~w(default compact), density <- ~w(default compact) do
      assigns = %{typography: typography, density: density}

      html =
        rendered_to_string(~H"""
        <Theme.scope mode="dark" palette="slate" typography={@typography} density={@density}>
          <p>Review checks</p>
        </Theme.scope>
        """)

      assert html =~ ~s(data-jidoka-typography="#{typography}")
      assert html =~ ~s(data-jidoka-density="#{density}")
      assert html =~ ~s(data-jidoka-theme="dark")
      assert html =~ ~s(data-jidoka-palette="slate")
    end
  end

  test "compact typography changes only body type and a nested scope has its own default" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Theme.scope typography="compact">
        <Theme.scope>Default again</Theme.scope>
      </Theme.scope>
      """)

    assert html =~ ~r/data-jidoka-typography="compact".*data-jidoka-typography="default"/s
    css = File.read!("priv/static/jidoka_ui.css")
    [_, rules] = Regex.run(~r/\.jidoka-ui\[data-jidoka-typography="compact"\]\s*\{([^}]*)\}/, css)
    assert String.trim(rules) == "--jidoka-type-body: var(--jidoka-type-control);"

    [{_, base} | _] = Stylesheet.rules(File.read!(Source.paths().css))
    sizes = Map.new(Stylesheet.declarations(base))
    assert sizes["--jidoka-type-body"] == "0.875rem"
    assert sizes["--jidoka-type-control"] == "0.8125rem"
  end

  test "each generated CSS palette matches the exported color values in both modes" do
    css = Stylesheet.tokens()
    exported = Source.paths().json |> File.read!() |> Jason.decode!()

    for {palette, modes} <- exported["palettes"],
        {mode, values} <- modes,
        {name, expected} <- values do
      actual = Stylesheet.resolve(css, palette, name, String.to_existing_atom(mode))
      assert Color.to_hex(actual) == expected, "#{palette} #{mode} #{name}"
    end
  end

  @studio %{
    "version" => 1,
    "base" => "plum",
    "id" => "studio",
    "light" => %{"accent" => "#005F58"},
    "dark" => %{}
  }

  test "Slate Graphite is a valid base and its preset name is reserved" do
    assert {:ok, copy} = Theme.validate(%{@studio | "base" => "slate-graphite", "light" => %{}})
    assert {:error, _} = Theme.validate(%{copy | "id" => "slate-graphite"})
    assigns = %{copy: copy}

    html =
      rendered_to_string(~H"""
      <Theme.scope custom={@copy} mode="dark" typography="compact">
        <Theme.scope palette="slate" mode="light">Slate</Theme.scope>
      </Theme.scope>
      """)

    assert html =~ ~s(data-jidoka-custom="studio")
    assert html =~ ~s(data-jidoka-palette="slate-graphite")
    assert html =~ ~s(data-jidoka-typography="compact")
    assert html =~ ~s(data-jidoka-palette="slate")
  end

  test "a custom palette inherits the other mode, round-trips and stays on one scope" do
    assert {:ok, palette} = Theme.validate(Jason.encode!(@studio))
    assert {:ok, ^palette} = Theme.validate(palette)
    assigns = %{palette: palette}

    html =
      rendered_to_string(~H"""
      <Theme.scope id="trial" style="width:100%" custom={@palette} mode="dark" density="compact">
        Trial
      </Theme.scope>
      <Theme.scope id="default" palette="forest">Default</Theme.scope>
      """)

    assert html =~ "width:100%;--jidoka-accent:"
    assert html =~ ~s(data-jidoka-custom="studio")
    assert html =~ ~s(data-jidoka-palette="plum")
    assert html =~ ~s(data-jidoka-density="compact")
    assert String.downcase(html) =~ "--jidoka-accent:light-dark(#005f58,#b04fa6)"
    assert html =~ ~s(data-jidoka-palette="forest")
    assert length(String.split(html, "--jidoka-accent:")) == 2
  end

  test "invalid documents never become style values" do
    for doc <- [
          Map.delete(@studio, "dark"),
          %{@studio | "id" => "plum"},
          %{@studio | "version" => 2},
          %{@studio | "base" => "studio"},
          %{@studio | "id" => "bad]{}"},
          Map.put(@studio, "more", true),
          put_in(@studio, ["light", "accent"], "#aaaaaa;display:none"),
          put_in(@studio, ["dark", "unknown"], "#FFFFFF"),
          put_in(@studio, ["light", "focus"], "#ffffff"),
          String.duplicate(" ", 4097) <> Jason.encode!(@studio),
          ~s({"version":1,"base":"plum","id":"studio","light":{"focus":"#111111","focus":"#222222"},"dark":{}})
        ] do
      assert {:error, _} = Theme.validate(doc), inspect(doc)
    end

    assigns = %{bad: put_in(@studio, ["light", "accent"], "url(unsafe)")}

    html =
      rendered_to_string(~H"""
      <Theme.scope custom={@bad} palette="ocean">Fallback</Theme.scope>
      """)

    assert html =~ ~s(data-jidoka-palette="ocean")
    refute html =~ "unsafe"
    refute html =~ "data-jidoka-custom"
  end

  test "a copy checks danger actions and keeps its base contrast standard" do
    bad = %{
      @studio
      | "dark" => %{"accent" => "#78E2D3", "accent-hover" => "#9EF3E8", "on-accent" => "#101817"}
    }

    assert {:error, message} = Theme.validate(bad)
    assert message =~ "danger-action"
    high = %{@studio | "base" => "high-contrast", "light" => %{"accent-ink" => "#666666"}}
    assert {:error, message} = Theme.validate(high)
    assert message =~ "7.0:1"

    for base <- Theme.palettes() do
      copy = %{@studio | "light" => %{}, "base" => base}
      assert {:ok, ^copy} = Theme.validate(copy)
      assert {:ok, ""} = Theme.declarations(copy)
    end
  end

  test "the editor posts both modes, with scoped labels and host event names" do
    assigns = %{doc: @studio}

    html =
      rendered_to_string(~H"""
      <Theme.editor id="account" draft={@doc} on_change="preview" on_save="store" />
      """)

    assert html =~ ~s(phx-change="preview")
    assert html =~ ~s(phx-submit="store")
    assert html =~ ~s(for="account-dark-focus")
    assert html =~ ~s(name="theme[light][accent-ink]")
    assert html =~ ~s(name="theme[dark][on-accent]")
    assert html =~ ~s(value="#005F58")
    assert html =~ ~s(value="slate-graphite")
    assert html =~ "Slate Graphite"
    assert {:ok, doc} = Theme.edit(@studio, %{"base" => "ocean", "id" => "copy"})
    assert doc == %{@studio | "base" => "ocean", "id" => "copy", "light" => %{}}
  end
end
