defmodule Jidoka.UI.DisclosureTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias Jidoka.UI.Chelekom.{Collapsible, PreviewCard, Tooltip, TreeSelect}

  test "a keyboard tooltip links its focusable trigger to the description" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Tooltip.tooltip id="info" focusable_trigger trigger_label="Details" on_open_change="hint">
        <:trigger>?</:trigger>
        <:arrow>^</:arrow>
        Changes take effect at midnight.
      </Tooltip.tooltip>
      """)

    assert html =~ ~s(aria-label="Details")
    assert html =~ ~s(tabindex="0")
    assert html =~ ~s(aria-describedby="info-popup")
    assert html =~ ~r/id="info-popup"[^>]+role="tooltip"/
    assert html =~ ~s(data-on-open-change="hint")
    assert html =~ "Changes take effect at midnight."
  end

  test "a preview starts closed and links its trigger to the hidden dialog" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <PreviewCard.preview_card id="user" on_open_change="preview">
        <:trigger>Profile</:trigger>
        Full profile
      </PreviewCard.preview_card>
      """)

    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~s(aria-controls="user-popup")
    assert html =~ ~r/id="user-popup"[^>]*role="dialog"[^>]* hidden/
    assert html =~ ~s(data-on-open-change="preview")
    assert html =~ "Full profile"
  end

  test "a collapsible labels its panel and can opt into find in page" do
    for {open, findable} <- [{true, false}, {false, true}, {false, false}] do
      assigns = %{open: open, findable: findable}

      html =
        rendered_to_string(~H"""
        <Collapsible.collapsible id="faq" open={@open} hidden_until_found={@findable}>
          <:trigger>Why?</:trigger>
          Answer
        </Collapsible.collapsible>
        """)

      assert html =~ ~s(aria-controls="faq-panel")
      assert html =~ ~s(aria-labelledby="faq-trigger")
      assert html =~ ~s(aria-expanded="#{open}")
      assert html =~ ~r/\shidden[\s=>]/ == not open
      assert html =~ ~s(hidden="until-found") == findable
    end
  end

  test "Escape restores focus only for an expanded tree picker" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <TreeSelect.tree_select id="branch" placeholder="Select a folder">
        <div role="tree">Folders</div>
      </TreeSelect.tree_select>
      """)

    assert html =~ "Select a folder"
    assert html =~ ~s(aria-haspopup="tree")
    assert html =~ ~s(aria-controls="branch-panel")
    assert html =~ ~s(phx-key="escape")
    assert html =~ "#branch [data-part=trigger][aria-expanded=true]"
    assert html =~ ~s(id="branch-panel")
  end
end
