defmodule Jidoka.UI.FieldTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1, render_component: 2]
  alias Jidoka.UI.Chelekom.{Chip, Field, Fieldset, FileInput, PillsInput, Toggle}

  test "descriptions and errors label the input in reading order" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Fieldset.fieldset id="account">
        <:legend>Profile</:legend>
        <Field.field
          :let={f}
          id="email"
          label="Email"
          name="address"
          valid
          errors={["Required", "Invalid"]}
        >
          <:description>Work email</:description>
          <input
            id={f.id}
            name={f.name}
            aria-describedby={f.describedby}
            aria-invalid={f.invalid && "true"}
          />
        </Field.field>
      </Fieldset.fieldset>
      """)

    assert html =~ ~s(aria-labelledby="account-legend")
    assert html =~ ~s(id="account-legend")
    assert html =~ ~s(for="email-control")
    assert html =~ ~s(id="email-control")
    assert html =~ ~s(aria-describedby="email-desc email-error-0 email-error-1")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~s(id="email-error-1")
    refute html =~ "data-valid"
  end

  test "disabled fields do not report validity" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Field.field :let={f} id="code" for="ref" label="Code" disabled errors={["Required"]}>
        <input id={f.id} disabled={f.disabled} />
      </Field.field>
      """)

    assert html =~ ~s(for="ref")
    assert html =~ ~r/<input id="ref" disabled/
    refute html =~ "data-invalid"
    refute html =~ "data-valid"
  end

  test "a multi-file form input posts a list and uses the form's error state" do
    form = to_form(%{"files" => ""}, as: "entry", errors: [files: {"Too large", []}])

    html =
      render_component(&FileInput.file_input/1,
        field: form[:files],
        multiple: true,
        accept: ".csv"
      )

    assert html =~ ~s(id="entry_files")
    assert html =~ ~s(name="entry[files][]")
    assert html =~ ~s(accept=".csv")
    assert html =~ ~s(aria-invalid="true")

    single = render_component(&FileInput.file_input/1, name: "file", required: true)
    assert single =~ ~s(name="file")
    assert single =~ "required"
    refute single =~ "aria-invalid"
  end

  test "a named toggle keeps its posted value in sync with the pressed state" do
    for pressed <- [true, false] do
      assigns = %{pressed: pressed}

      html =
        rendered_to_string(~H"""
        <Toggle.toggle
          id="wrap"
          name="wrap"
          pressed={@pressed}
          value="yes"
          unchecked_value="no"
          on_change="wrap"
        >
          Wrap lines
        </Toggle.toggle>
        """)

      assert html =~ ~s(aria-pressed="#{pressed}")
      assert html =~ ~r/type="hidden"[^>]*name="wrap"[^>]*value="no"/
      assert html =~ ~r/type="checkbox"[^>]*name="wrap"[^>]*value="yes"/
      assert html =~ ~r/\schecked[\s>]/ == pressed
      assert html =~ ~s(data-on-change="wrap")
    end
  end

  test "selected chips and the next draft use separate fields" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <PillsInput.pills_input id="tags" input_name="draft" on_add="add">
        <:pills>
          <Chip.chip id="qa" name="tags[]" value="qa" checked>QA</Chip.chip>
        </:pills>
      </PillsInput.pills_input>
      """)

    assert html =~ ~r/name="tags\[\]"[^>]*value="qa"[^>]*checked/
    assert html =~ ~s(name="draft")
    assert html =~ ~s(phx-keydown="add")
    assert html =~ ~s(phx-key="Enter")
  end
end
