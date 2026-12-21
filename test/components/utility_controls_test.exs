defmodule Jidoka.UI.UtilityControlsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]

  alias Jidoka.UI.Chelekom.{
    ActionIcon,
    CloseButton,
    JsonInput,
    LoadingOverlay,
    MaskInput,
    RollingNumber
  }

  alias Jidoka.UI.Directory

  test "invalid JSON stays editable and cannot close its textarea" do
    html =
      render_component(&JsonInput.json_input/1,
        name: "data",
        value: "</textarea><b>",
        invalid: true
      )

    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~s(spellcheck="false")
    assert html =~ "&lt;/textarea&gt;&lt;b&gt;"
    assert length(Regex.scan(~r/<\/textarea>/, html)) == 1
  end

  test "masked values preserve leading zeros and the host keyboard hint" do
    html =
      render_component(&MaskInput.mask_input/1,
        id: "pin",
        name: "pin",
        value: "01-23",
        mask: "99-99",
        inputmode: "numeric"
      )

    assert html =~ ~s(data-mask="99-99")
    assert html =~ ~s(inputmode="numeric")
    assert html =~ ~s(value="01-23")
    assert html =~ ~s(phx-hook="MaskInput")
  end

  test "a hidden overlay does not intercept clicks or announce status" do
    for visible <- [true, false] do
      html =
        render_component(&LoadingOverlay.loading_overlay/1,
          id: "busy",
          visible: visible,
          label: "Saving"
        )

      assert html =~ ~s(aria-label="Saving")
      assert html =~ ~s(role="status")
      assert html =~ ~s(aria-hidden="true") == not visible
      assert html =~ "pointer-events: none" == not visible
    end
  end

  test "a tool card names its actions and shows the count before JavaScript runs" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Directory.tool_card
        name="Queue"
        category="Jobs"
        description="Review pending work"
        availability="Online"
        capabilities={["Review", "Retry"]}
      >
        <:media><RollingNumber.rolling_number id="jobs" value={12} /></:media>
        <:actions>
          <ActionIcon.action_icon label="Retry jobs" phx-click="retry">↻</ActionIcon.action_icon>
          <CloseButton.close_button label="Dismiss queue" phx-click="dismiss" />
        </:actions>
      </Directory.tool_card>
      """)

    assert html =~ ~s(aria-label="Capabilities")
    assert html =~ "Online"
    assert html =~ ~r/id="jobs"[^>]*data-value="12"[^>]*>12<\/span>/
    assert html =~ ~r/aria-label="Retry jobs"[^>]*phx-click="retry"/
    assert html =~ ~r/aria-label="Dismiss queue"[^>]*phx-click="dismiss"/
  end
end
