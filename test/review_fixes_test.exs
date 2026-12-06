defmodule Jidoka.UI.ReviewFixesTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  @js "priv/static/jidoka_ui"

  describe "data_table expansion" do
    test "rejects a stream table" do
      assigns = %{rows: [{"r1", %{id: "r1"}}]}

      assert_raise ArgumentError, ~r/stream_id/, fn ->
        rendered_to_string(~H"""
        <UI.Table.data_table label="Runs" rows={@rows} stream_id="runs">
          <:col :let={{_id, r}} label="A">{r.id}</:col>
          <:expansion :let={{_id, r}}>{r.id}</:expansion>
        </UI.Table.data_table>
        """)
      end
    end

    test "needs row_id" do
      assigns = %{rows: [%{id: "r1"}]}

      assert_raise ArgumentError, ~r/row_id/, fn ->
        rendered_to_string(~H"""
        <UI.Table.data_table label="Runs" rows={@rows}>
          <:col :let={{_id, r}} label="A">{r.id}</:col>
          <:expansion :let={{_id, r}}>{r.id}</:expansion>
        </UI.Table.data_table>
        """)
      end
    end
  end

  test "hidden_columns drops the empty entry from column_menu params" do
    keys = ~w(a b c)
    assert UI.Table.hidden_columns(keys, %{"columns" => ["", "a", "c"]}) == ["b"]
    assert UI.Table.hidden_columns(keys, %{"columns" => [""]}) == keys
    assert UI.Table.hidden_columns(keys, %{}) == keys
  end

  describe "confirm_dialog" do
    test "sends the item id and checks the confirmation on the server" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.confirm_dialog
          id="c"
          target="Billing agent"
          item_id="agent-42"
          action="Delete"
          effect="Final."
          on_confirm="del"
        />
        """)

      assert html =~ ~s(name="item_id" value="agent-42")
      assert UI.Overlay.confirmed?(%{"confirmation" => "Billing agent"}, "Billing agent")
      refute UI.Overlay.confirmed?(%{"confirmation" => "billing agent"}, "Billing agent")
      refute UI.Overlay.confirmed?(%{}, "Billing agent")
    end

    test "item_id defaults to the target" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.confirm_dialog id="c" target="prod" action="Delete" effect="Final." on_confirm="del" />
        """)

      assert html =~ ~s(name="item_id" value="prod")
    end
  end

  test "the character counter ignores a maxlength that is not a whole number" do
    for maxlength <- ["", "abc", "-1", "2.5"] do
      assigns = %{maxlength: maxlength}

      html =
        rendered_to_string(~H"""
        <UI.Field.input id="n" name="n" label="Name" value="abc" counter maxlength={@maxlength} />
        """)

      assert html =~ "3 characters"
    end

    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Field.input id="n" name="n" label="Name" value="abcd" counter maxlength="3" />
      """)

    assert html =~ "4 of 3 characters"

    assigns = %{}

    padded =
      rendered_to_string(~H"""
      <UI.Field.input id="p" name="p" label="Name" value="abc" counter maxlength=" 200 " />
      """)

    assert padded =~ "3 of 200 characters"
    assert html =~ ~s(data-over="true")
  end

  test "dialogs, drawers, and popovers share one Escape stack" do
    for file <- ~w(focus_trap drawer popover) do
      source = File.read!("#{@js}/chelekom/#{file}.js")
      assert source =~ ~s(from "./escape_stack.js")
      assert source =~ "ownsEscape(this, e)"
      assert source =~ "pushLayer(this)"
      assert source =~ "popLayer(this)"
    end
  end

  test "typeahead asks the tree to move focus, and shortcut help skips editors" do
    components = File.read!("#{@js}/components.js")
    tree = File.read!("#{@js}/chelekom/tree.js")

    assert components =~ "jidoka:focus-item"
    assert tree =~ ~s(addEventListener("jidoka:focus-item")
    assert components =~ "isContentEditable"
  end
end
