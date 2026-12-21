defmodule Jidoka.UI.InputControlsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]

  alias Jidoka.UI.Chelekom.{
    Autocomplete,
    CheckboxGroup,
    NumberField,
    OtpField,
    RadioGroup,
    Rating,
    SegmentedControl,
    Select,
    Slider,
    TagsInput,
    ToggleGroup
  }

  test "a multi-select submits each chosen value and keeps the label and list linked" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Select.select id="city" label="Cities" name="city" value={["lhr", "syd"]} multiple required>
        <:option value="lhr" group="Europe">London</:option>
        <:option value="cdg" group="Europe" disabled>Paris</:option>
        <:option value="syd" group="Pacific">Sydney</:option>
      </Select.select>
      """)

    assert html =~ ~s(aria-labelledby="city-label")
    assert html =~ ~s(aria-controls="city-popup")
    assert html =~ ~s(id="city-popup")
    assert html =~ ~s(aria-multiselectable="true")
    assert html =~ ~s(aria-required="true")
    assert length(Regex.scan(~r/aria-selected="true"/, html)) == 2
    assert length(Regex.scan(~r/name="city\[\]"/, html)) == 2
    refute html =~ ~r/<input[^>]+value="cdg"/
  end

  test "a search result keeps its machine value separate from the display name" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Autocomplete.autocomplete id="airport" name="origin" value="LHR" clear>
        <:option value="LHR" group="London">Heathrow</:option>
        <:option value="LGW" group="London">Gatwick</:option>
        <:empty>No airports</:empty>
      </Autocomplete.autocomplete>
      """)

    assert html =~ ~s(id="airport-input")
    assert html =~ ~s(name="origin" value="LHR")
    assert html =~ ~s(role="status")
    assert html =~ ~s(role="listbox")
    assert html =~ "Heathrow"
    assert html =~ "No airports"
  end

  test "select all exposes a mixed state that cannot submit an extra value" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <CheckboxGroup.checkbox_group id="sources" name="evidence">
        <:label>Sources</:label>
        <:select_all>All sources</:select_all>
        <:item value="logs" checked>Logs</:item>
        <:item value="notes">Notes</:item>
      </CheckboxGroup.checkbox_group>
      """)

    assert html =~ ~s(aria-labelledby="sources-label")
    assert html =~ ~s(aria-checked="mixed")
    assert html =~ ~s(aria-checked="true")
    assert html =~ ~s(aria-checked="false")
    assert length(Regex.scan(~r/name="evidence\[\]"/, html)) == 2
  end

  test "radio and segmented controls each have one initial selection" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <RadioGroup.radio_group id="mode" name="mode" value="auto" on_change="set-mode">
        <:option value="manual">Manual</:option>
        <:option value="auto">Auto</:option>
        <:option value="off" disabled>Off</:option>
      </RadioGroup.radio_group>
      <SegmentedControl.segmented_control
        id="size"
        name="size"
        value="sm"
        options={[{"Small", "sm"}, {"Large", "lg"}]}
      />
      """)

    assert html =~ ~s(data-on-change="set-mode")
    assert html =~ ~s(aria-checked="true")
    assert html =~ ~s(name="mode")
    assert html =~ ~r/<input[^>]*name="size"[^>]*value="sm"[^>]*checked/
    refute html =~ ~r/<input[^>]*value="lg"[^>]*checked/
  end

  test "independent toggles keep several pressed values in the same form field" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <ToggleGroup.toggle_group id="format" name="style" multiple value={["b", "i"]}>
        <:item value="b">Bold</:item>
        <:item value="i">Italic</:item>
        <:item value="u">Underline</:item>
      </ToggleGroup.toggle_group>
      """)

    assert length(Regex.scan(~r/aria-pressed="true"/, html)) == 2
    assert html =~ ~s(aria-pressed="false")
    assert length(Regex.scan(~r/name="style\[\]"/, html)) == 2
  end

  test "range thumbs keep distinct names and values when the range is vertical" do
    html =
      render_component(&Slider.slider/1,
        id: "range",
        name: "price",
        values: [10, 70],
        orientation: "vertical",
        thumb_labels: ["Minimum price", "Maximum price"],
        on_commit: "save"
      )

    for label <- ["Minimum price", "Maximum price"], do: assert(html =~ ~s(aria-label="#{label}"))
    for v <- [10, 70], do: assert(html =~ ~s(aria-valuenow="#{v}"))
    assert html =~ ~s(aria-orientation="vertical")
    assert length(Regex.scan(~r/name="price\[\]"/, html)) == 2
    assert html =~ ~s(data-on-commit="save")
  end

  test "the number field submits the raw value to its host form" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <NumberField.number_field
        id="units"
        name="count"
        form="cart"
        value={23}
        min={1}
        max={99}
        format={%{useGrouping: true}}
        on_commit="save"
      >
        <:scrub_area>Units</:scrub_area>
      </NumberField.number_field>
      """)

    assert html =~ ~s(data-on-commit="save")
    assert html =~ ~s(aria-controls="units-input")
    assert html =~ ~s(aria-label="Decrease")
    assert html =~ ~s(aria-label="Increase")
    assert html =~ ~r/<input[^>]*type="number"[^>]*name="count"[^>]*value="23"/
    assert html =~ ~s(form="cart")
  end

  test "a grouped passcode has six labelled slots and submits one combined value" do
    html =
      render_component(&OtpField.otp_field/1,
        id: "code",
        name: "otp",
        length: 6,
        value: "041203",
        group: 3,
        separator: "-",
        on_complete: "verify"
      )

    for i <- 1..6, do: assert(html =~ ~s(aria-label="Character #{i} of 6"))
    assert length(Regex.scan(~r/name="otp"/, html)) == 1
    assert html =~ ~s(value="041203")
    assert html =~ ~s(data-on-complete="verify")
    assert html =~ ~s(data-part="separator")
  end

  test "a half-star rating has one selected value and can be cleared" do
    html =
      render_component(&Rating.rating/1,
        id: "score",
        name: "score",
        count: 5,
        precision: 0.5,
        value: 3.5,
        clearable: true
      )

    assert html =~ ~s(aria-label="No rating")
    assert length(Regex.scan(~r/aria-checked="true"/, html)) == 1
    assert html =~ ~s(value="3.5")
    assert html =~ ~s(aria-label="5 of 5")
  end

  test "remove actions escape tag text and the draft has a separate field" do
    html =
      render_component(&TagsInput.tags_input/1,
        id: "labels",
        name: "labels",
        input_name: "draft",
        tags: ["safe", "<item>"],
        on_add: "add",
        on_remove: "remove"
      )

    assert html =~ ~s(aria-label="Remove &lt;item&gt;")
    refute html =~ "<item>"
    assert html =~ ~s(name="draft")
    assert html =~ "remove"
  end
end
