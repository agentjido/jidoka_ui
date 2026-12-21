defmodule Jidoka.UI.SparklineTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]
  alias Jidoka.UI.Chelekom.Sparkline

  test "empty series have no plot, point or baseline" do
    for type <- ~w(line area bar) do
      html =
        render_component(&Sparkline.sparkline/1,
          values: [],
          type: type,
          last_point: true,
          baseline: true
        )

      assert html =~ ~s(aria-hidden="true")
      refute html =~ ~r/<(rect|circle|line|path)\b/
    end
  end

  test "a single value and a flat series stay centered without division by zero" do
    one = render_component(&Sparkline.sparkline/1, values: [3], last_point: true, smooth: true)
    assert one =~ ~r/<circle[^>]*cx="60\.0"[^>]*cy="18\.0"/
    refute one =~ " C "

    flat = render_component(&Sparkline.sparkline/1, values: [3, 3], smooth: false)
    assert flat =~ ~r/d="M [\d.]+ 18\.0 L [\d.]+ 18\.0"/
  end

  test "an area spanning zero has a baseline, a closed fill and an accessible summary" do
    html =
      render_component(&Sparkline.sparkline/1,
        type: "area",
        values: [-2, 1.0, "2"],
        baseline: true,
        smooth: true,
        last_point: true,
        aria_label: "Rising from -2 to 2"
      )

    assert html =~ ~s(role="img")
    assert html =~ ~s(aria-label="Rising from -2 to 2")
    refute html =~ ~s(aria-hidden="true")
    assert html =~ ~r/<line[^>]*y1="18\.0"[^>]*y2="18\.0"/
    assert html =~ ~r/<path[^>]* C [^>]* Z"/
    assert html =~ "<circle"
  end

  test "bar charts honor a fixed domain and a flat series fills the available height" do
    html =
      render_component(&Sparkline.sparkline/1, type: "bar", values: [1, 2, 3], min: 0, max: 4)

    assert length(Regex.scan(~r/<rect\b/, html)) == 3
    refute html =~ "<path"
    flat = render_component(&Sparkline.sparkline/1, type: "bar", values: [7, 7])
    assert flat =~ ~r/<rect[^>]*height="33\.5"/
  end
end
