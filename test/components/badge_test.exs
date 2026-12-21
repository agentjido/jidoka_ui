defmodule Jidoka.UI.BadgeTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]
  alias Jidoka.UI.Chelekom.Badge

  test "show and hide commands keep their order and target separate badges" do
    commands = Badge.show_badge("#saved") |> Badge.hide_badge("#draft")

    assert [["show", %{"to" => "#saved"}], ["hide", %{"to" => "#draft"}]] =
             commands |> Jason.encode!() |> Jason.decode!()
  end

  test "each anchored indicator is drawn once at its requested edge" do
    for {flag, vertical, horizontal} <- [
          {:top_left_indicator, "top-0", "left-0"},
          {:top_center_indicator, "top-0", "right-1/2"},
          {:top_right_indicator, "top-0", "right-0"},
          {:middle_left_indicator, "top-2/4", "left-0"},
          {:middle_right_indicator, "top-2/4", "right-0"},
          {:bottom_left_indicator, "bottom-0", "left-0"},
          {:bottom_center_indicator, "bottom-0", "right-1/2"},
          {:bottom_right_indicator, "bottom-0", "right-0"}
        ] do
      html = render_component(&Badge.badge/1, [{flag, true}, indicator_size: "small"])
      assert [[_, classes]] = Regex.scan(~r/<span class="indicator ([^"]+)"/, html)
      assert vertical in String.split(classes)
      assert horizontal in String.split(classes)
      assert classes =~ "size-2.5!"
      refute html =~ Atom.to_string(flag)
    end
  end

  test "the dismiss action has a name and targets its own badge on either side" do
    for side <- [:left_dismiss, :right_dismiss, :dismiss] do
      assigns = %{opts: [{side, true}]}

      html =
        rendered_to_string(~H"""
        <Badge.badge id="draft" icon="hero-document" right_icon {@opts}>Draft</Badge.badge>
        """)

      assert html =~ ~s(role="status")
      assert html =~ ~s(aria-label="close")
      assert html =~ "#draft"
      assert html =~ "hero-document"
      assert length(Regex.scan(~r/<button/, html)) == 1
      assert html =~ ~r/<button.*Draft/s == (side == :left_dismiss)
    end
  end

  test "a circular counter can sit on any corner without adding a border" do
    for corner <- ~w(top-left top-right bottom-left bottom-right) do
      assigns = %{corner: corner}

      html =
        rendered_to_string(~H"""
        <Badge.badge badge_position={@corner} size="extra_small" variant="transparent" circle indicator>
          2
        </Badge.badge>
        """)

      assert html =~ "absolute"
      for edge <- String.split(corner, "-"), do: assert(html =~ "#{edge}-0")
      assert html =~ "size-6"
      assert html =~ "border-transparent"
      refute html =~ "px-2"
    end
  end
end
