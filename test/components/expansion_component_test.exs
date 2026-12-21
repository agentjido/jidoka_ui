defmodule Jidoka.UI.ExpansionComponentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  alias Jidoka.UI

  test "date inputs keep the host's form names and use ISO values" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Field.date_range
        id="window"
        name="settings[window]"
        label="Release dates"
        start_value={~D[2026-11-10]}
        end_value="2026-11-12"
        min={~D[2026-11-01]}
        end_errors={["Choose another date"]}
      />
      <UI.DatePicker.date_picker
        id="release-date"
        name="settings[release_date]"
        label="Release date"
        value={~D[2026-11-12]}
        on_select="select-date"
        on_month_change="change-month"
        errors={["Date unavailable"]}
      />
      """)

    assert html =~ ~s(name="settings[window][start]")
    assert html =~ ~s(name="settings[window][end]")
    assert html =~ ~s(value="2026-11-10")
    assert html =~ ~s(min="2026-11-01")
    assert html =~ ~s(aria-describedby="window-end-errors")
    assert html =~ ~s(name="settings[release_date]" value="2026-11-12")
    assert html =~ ~s(aria-describedby="release-date-errors")
  end

  test "text-only reorder slots render a stable item ID and independent keyboard controls" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Collection.reorder_list id="queue" label="Release queue" on_move="move" on_drop="drop">
        <:item id="checks" label="Checks" />
        <:item id="publish" label="Publish" />
      </UI.Collection.reorder_list>
      """)

    assert html =~ ~s(id="queue-item-checks")
    assert html =~ ~s(data-reorder-id="publish")
    assert html =~ ~s(phx-hook="JidokaReorder")
    assert html =~ ~s(data-on-drop="drop")
    assert html =~ ~s(aria-label="Move down Checks")
    assert html =~ ~s(phx-value-direction="down")
  end

  test "marketing feature and plan slots support data without inner markup" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Marketing.feature_grid title="Release features">
        <:item title="Review evidence" description="Inspect the revision." />
      </UI.Marketing.feature_grid>
      <UI.Marketing.pricing title="Plans">
        <:plan name="Developer" price="Free" />
        <:plan name="Team" price="$29" highlight />
      </UI.Marketing.pricing>
      """)

    assert html =~ "<h3>Review evidence</h3>"
    assert html =~ "Inspect the revision."
    assert html =~ "<h3>Developer</h3>"
    assert html =~ "data-highlight"
  end

  test "marketing FAQ and a link group have native markup without hooks" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Marketing.site_header>
        <:brand>Release desk</:brand>
        <:item href="#faq" label="FAQ" current />
      </UI.Marketing.site_header>
      <UI.Marketing.faq id="faq" title="Questions">
        <:question title="Who can approve?" open>Users with permission.</:question>
      </UI.Marketing.faq>
      """)

    assert html =~ ~s(href="#faq")
    assert html =~ ~s(aria-current="page")
    assert html =~ "<details"
    assert html =~ "Who can approve?"
    refute html =~ "phx-hook"
  end

  test "charts expose their values in text and normalize small fractional distributions" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Chart.bar_chart title="Change" values={[{"Increase", 2}, {"Decrease", -2}]} />
      <UI.Chart.distribution_chart title="Distribution">
        <:segment label="First" value={0.1} tone="accent" />
        <:segment label="Second" value={0.1} tone="info" />
      </UI.Chart.distribution_chart>
      """)

    assert html =~ "--jidoka-bar-zero: 50.0%"
    assert html =~ "--jidoka-bar-start: 0.0%"
    assert html =~ ~s(<data value="-2">-2</data>)
    assert length(Regex.scan(~r/inline-size: 50.0%/, html)) == 2
  end
end
