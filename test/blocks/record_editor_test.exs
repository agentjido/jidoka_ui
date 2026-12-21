defmodule Jidoka.UI.RecordEditorTest do
  use ExUnit.Case, async: true
  import Phoenix.Component, only: [to_form: 2]
  import Phoenix.LiveViewTest, only: [render_component: 2]
  alias Jidoka.UI.RecordEditor

  test "each editor variant submits only the fields for its task" do
    variants = %{
      "basic" => [],
      "profile" => ~w(email role),
      "metadata" => ~w(source_url label),
      "event" => ~w(date time zone)
    }

    for {variant, fields} <- variants do
      html = record(variant: variant)
      assert html =~ ~s(phx-submit="save")
      assert html =~ ~s(phx-change="validate")
      assert html =~ ~s(phx-click="cancel")
      assert html =~ "Air &amp; water"

      for field <- ~w(title summary status) ++ fields do
        assert html =~ ~s(name="record[#{field}]"), "#{variant} must include #{field}"
      end

      for other <- Enum.flat_map(Map.values(variants), & &1) -- fields do
        refute html =~ ~s(name="record[#{other}]"), "#{variant} must omit #{other}"
      end
    end
  end

  test "pending and read-only forms prevent a second submission" do
    pending = record(pending: true)
    assert pending =~ ~s(aria-busy="true")
    assert pending =~ ~r/<fieldset[^>]*disabled/
    assert pending =~ ~r/<button[^>]*type="submit"[^>]*disabled/
    assert pending =~ "Saving…"

    locked = record(read_only: true)
    assert locked =~ ~r/<fieldset[^>]*disabled/
    assert locked =~ "Close"
    refute locked =~ ~s(type="submit")
  end

  test "switching to inline edit replaces the edit action with a focused form" do
    opts = [
      id: "owner",
      label: "Owner",
      value: "Alex",
      form: to_form(%{"value" => "Alex"}, as: :owner),
      on_edit: "edit",
      on_submit: "save",
      on_cancel: "cancel"
    ]

    view = render_component(&RecordEditor.inline/1, opts)
    assert view =~ ~s(phx-click="edit")
    assert view =~ "Alex"
    refute view =~ "<form"

    edit = render_component(&RecordEditor.inline/1, [editing: true] ++ opts)
    assert edit =~ ~s(phx-submit="save")
    assert edit =~ ~s(phx-click="cancel")
    assert edit =~ ~s(name="owner[value]")
    assert edit =~ "#owner-value"
    refute edit =~ ~s(phx-click="edit")
  end

  test "a projected enum submits its key and has an error description" do
    fields = [
      %{
        "key" => "size",
        "label" => "Size",
        "type" => "enum",
        "value" => "S",
        "required" => true,
        "options" => [{"Small", "S"}, {"Large", "L"}],
        "error" => "Unavailable"
      }
    ]

    html =
      render_component(&RecordEditor.field_form/1, id: "details", fields: fields, label: "Edit")

    assert html =~ ~s(name="record[size]")
    assert html =~ "Unavailable"
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~r/<button[^>]*type="submit"[^>]*disabled/
  end

  defp record(changes) do
    form = to_form(%{"title" => "Air & water", "status" => "draft"}, as: :record)

    defaults = [
      id: "editor",
      form: form,
      reference: "ID-4",
      on_submit: "save",
      on_change: "validate",
      on_cancel: "cancel"
    ]

    render_component(&RecordEditor.record_form/1, Keyword.merge(defaults, changes))
  end
end
