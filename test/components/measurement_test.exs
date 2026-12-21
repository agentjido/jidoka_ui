defmodule Jidoka.UI.MeasurementTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]
  alias Jidoka.UI.Chelekom.{Countdown, Meter, NumberFormatter, SemiCircleProgress}

  test "the meter and both gauges report the same bounded value as the visible fill" do
    for {value, bounded} <- [{-1, 10}, {15, 15}, {99, 20}] do
      opts = [id: "items", label: "Items", min: 10, max: 20, value: value]
      meter = render_component(&Meter.meter/1, opts)
      assert meter =~ ~s(aria-valuenow="#{bounded}")
      assert meter =~ ~s(aria-labelledby="items-label")

      for shape <- ~w(semi full) do
        gauge =
          render_component(&SemiCircleProgress.semi_circle_progress/1, [shape: shape] ++ opts)

        assert gauge =~ ~s(aria-valuenow="#{bounded}")
        assert gauge =~ ~s(aria-label="Items")
        assert gauge =~ ~s(stroke-dashoffset="0.0") == (bounded == 20)
      end
    end
  end

  test "countdown units carry missing hours into minutes and stop at zero" do
    units = ~w(minutes seconds)
    assert Countdown.split(3661, units) == [{"minutes", 61}, {"seconds", 1}]
    assert Countdown.split(-1, units) == [{"minutes", 0}, {"seconds", 0}]

    html =
      render_component(&Countdown.countdown/1,
        id: "timer",
        seconds: 3661,
        units: units,
        separator: ":",
        show_labels: true,
        on_complete: "finished"
      )

    assert html =~ ~s(role="timer")
    assert html =~ ~s(aria-live="off")
    assert html =~ ~s(aria-label="61 minutes")
    assert html =~ ~s(data-on-complete="finished")
  end

  test "a past absolute deadline wins over a relative duration" do
    for target <- [~U[2000-01-01 00:00:00Z], ~N[2000-01-01 00:00:00], "2000-01-01T00:00:00Z"] do
      html =
        render_component(&Countdown.countdown/1,
          id: "timer",
          target: target,
          seconds: 60,
          announce: true
        )

      assert html =~ "data-complete"
      assert html =~ ~s(aria-live="polite")
      assert html =~ ~s(aria-label="0 seconds")
    end
  end

  test "formatting keeps the sign, decimal precision and requested separators" do
    html =
      render_component(&NumberFormatter.number_formatter/1,
        value: "-12345.5",
        thousand_separator: ".",
        decimal_separator: ",",
        decimal_scale: 2,
        suffix: " kg"
      )

    assert html =~ "-12.345,50 kg"

    plain =
      render_component(&NumberFormatter.number_formatter/1,
        value: 12_000,
        thousand_separator: false
      )

    assert plain =~ "12000"
    refute plain =~ "12,000"
  end
end
