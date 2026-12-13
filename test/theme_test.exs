defmodule Jidoka.UI.ThemeTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  alias Jidoka.UI.Theme
  alias Jidoka.UI.Tokens.{Stylesheet, Source, Contrast}

  test "every shipped palette has a unique name and a complete contrast report" do
    names = Source.load()["palettes"]
    assert length(names) == 9
    assert names == Enum.uniq(names)
    assert names == Stylesheet.palettes()
    assert length(Contrast.check()) == 2 * length(names) * length(Contrast.pairs())
    broken = update_in(Stylesheet.tokens(), ["plum"], &Map.delete(&1, "--jidoka-focus"))
    assert_raise ArgumentError, ~r/plum.*focus/, fn -> Contrast.check(broken) end
  end

  @studio %{
    "version" => 1,
    "base" => "plum",
    "id" => "studio",
    "light" => %{"accent" => "#005F58"},
    "dark" => %{}
  }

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
    assert {:ok, doc} = Theme.edit(@studio, %{"base" => "ocean", "id" => "copy"})
    assert doc == %{@studio | "base" => "ocean", "id" => "copy", "light" => %{}}
  end
end
