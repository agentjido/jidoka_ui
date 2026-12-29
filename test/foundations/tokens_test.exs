defmodule Jidoka.UI.TokensTest do
  use ExUnit.Case, async: true
  import ExUnit.CaptureIO

  alias Jidoka.UI.Tokens.{Color, Contrast, Lint, Stylesheet}
  alias Mix.Tasks.JidokaUi.Scores

  @css_path Path.expand("../../priv/static/jidoka_ui.css", __DIR__)

  # Ratchets from the score log. Lower them when a step removes a failure.
  @max_contrast_failures 0
  @max_raw_colors 0

  setup_all do
    tokens = @css_path |> Stylesheet.read() |> Stylesheet.tokens()
    {:ok, tokens: tokens, results: Contrast.check(tokens)}
  end

  test "colors evaluate the token syntax" do
    assert Color.eval("white", :light) == {:ok, {1.0, 1.0, 1.0, 1.0}}
    assert Color.eval("light-dark(white, black)", :dark) == {:ok, {+0.0, +0.0, +0.0, 1.0}}
    assert Color.to_hex(elem(Color.eval("hsl(0 100% 50%)", :light), 1)) == "#ff0000"
    {:ok, grey} = Color.eval("color-mix(in srgb, white, black 50%)", :light)
    assert Color.to_hex(grey) == "#808080"
    assert_in_delta Color.contrast({1.0, 1.0, 1.0, 1.0}, {0.0, 0.0, 0.0, 1.0}), 21.0, 0.01
  end

  test "every palette resolves every token pair", %{tokens: tokens, results: results} do
    assert Map.keys(tokens) |> Enum.sort() == Enum.sort(Stylesheet.palettes())
    assert length(results) > 600
  end

  test "contrast failures do not increase", %{results: results} do
    failures = Contrast.failures(results)

    assert length(failures) <= @max_contrast_failures,
           Enum.map_join(
             failures,
             "\n",
             &"#{&1.palette} #{&1.mode} #{&1.foreground} on #{&1.background}: #{&1.ratio}"
           )
  end

  test "body text passes in every palette and mode", %{results: results} do
    for r <- results, r.kind == :text, r.foreground in ~w(--jidoka-text --jidoka-muted) do
      assert r.pass, "#{r.palette} #{r.mode} #{r.foreground} on #{r.background}: #{r.ratio}"
    end
  end

  test "scrollbar thumbs contrast with the surface below the transparent track", %{tokens: tokens} do
    css = Stylesheet.read(@css_path)
    assert css =~ "scrollbar-color: var(--jidoka-control-border) transparent;"
    assert css =~ ~r/:not\(\.chelekom-scroll_area__viewport\)[^{]*\{\s*scrollbar-width: thin;/

    for palette <- Stylesheet.palettes(),
        mode <- [:light, :dark],
        surface <- ~w(canvas work-plane well floating selected-surface) do
      thumb = Stylesheet.resolve(tokens, palette, "--jidoka-control-border", mode)
      background = Stylesheet.resolve(tokens, palette, "--jidoka-#{surface}", mode)
      assert Color.contrast(thumb, background) >= 3.0, "#{palette} #{mode} on #{surface}"
    end
  end

  test "the high-contrast and colorblind palettes keep their R1 and R2 values", %{tokens: tokens} do
    hc = fn name, mode ->
      tokens |> Stylesheet.resolve("high-contrast", name, mode) |> Color.to_hex()
    end

    cb = fn name, mode ->
      tokens |> Stylesheet.resolve("colorblind", name, mode) |> Color.to_hex()
    end

    assert hc.("--jidoka-text", :light) == "#0a0c0e"
    assert hc.("--jidoka-focus", :dark) == "#ffd33d"
    assert hc.("--jidoka-danger", :light) == "#a1111f"
    assert cb.("--jidoka-success", :light) == "#0a5ec2"
    assert cb.("--jidoka-danger", :dark) == "#ffa657"
  end

  test "raw colors outside token blocks do not increase" do
    findings = Lint.scan(Lint.default_paths(Path.expand("../..", __DIR__)))
    assert length(findings) <= @max_raw_colors, inspect(findings)
  end

  test "the score report includes all three asset checks" do
    output = capture_io(fn -> Scores.run([]) end)
    assert output =~ "0 gating failures"
    assert output =~ "0 raw colors"
    assert output =~ ~r/CSS [1-9]\d* bytes, JS [1-9]\d* bytes/
  end
end
