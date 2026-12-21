defmodule Jidoka.UI.MenuTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias Jidoka.UI.Chelekom.{ContextMenu, Menu, Menubar, NavigationMenu}

  test "the current page remains a link and only one dropdown is in the tab order" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <NavigationMenu.navigation_menu id="nav">
        <:item label="Dashboard" href="/home" active />
        <:item label="Settings" value="settings"><a href="/account">Account</a></:item>
        <:item label="Tools"><a href="/search">Search</a></:item>
      </NavigationMenu.navigation_menu>
      """)

    assert html =~ ~r/href="\/home"[^>]*aria-current="page"/

    assert html =~
             ~r/<button[^>]*data-value="settings"[^>]*aria-controls="nav-popup"[^>]*tabindex="0"/

    assert html =~ ~s(id="nav-popup")
    assert html =~ ~s(href="/account")
    assert length(Regex.scan(~r/tabindex="0"/, html)) == 1
  end

  test "the first enabled menu receives focus and its popup has a name" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Menubar.menubar id="tools">
        <:menu label="Edit" disabled>
          <Menu.menu_item>Copy</Menu.menu_item>
        </:menu>
        <:menu label="Help">
          <Menu.menu_item>About</Menu.menu_item>
        </:menu>
      </Menubar.menubar>
      """)

    assert html =~ ~s(role="menubar")
    assert html =~ ~r/aria-controls="tools-popup-0"[^>]*aria-disabled="true"[^>]*tabindex="-1"/
    assert html =~ ~r/aria-controls="tools-popup-1"[^>]*tabindex="0"/
    assert html =~ ~r/id="tools-popup-1"[^>]*role="menu"[^>]*aria-label="Help"/
  end

  test "both triggers preserve row roles, selection state and change events" do
    assigns = %{}

    menu =
      rendered_to_string(~H"""
      <Menu.menu id="actions" on_open_change="opened">
        <:trigger>View options</:trigger>
        <:item type="label">Display</:item>
        <:item type="checkbox" checked on_change="wrap">Wrap lines</:item>
        <:item type="radio" name="density" value="small" on_change="resize">Compact</:item>
        <:item type="separator" />
        <:item type="link" href="/help">Help</:item>
        <:item disabled>Archive</:item>
        <:submenu label="More">
          <Menu.menu_item phx-click="copy">Copy</Menu.menu_item>
        </:submenu>
      </Menu.menu>
      """)

    context =
      rendered_to_string(~H"""
      <ContextMenu.context_menu id="context" on_open_change="opened">
        <:trigger><button>View options</button></:trigger>
        <:item type="label">Display</:item>
        <:item type="checkbox" checked on_change="wrap">Wrap lines</:item>
        <:item type="radio" name="density" value="small" on_change="resize">Compact</:item>
        <:item type="separator" />
        <:item type="link" href="/help">Help</:item>
        <:item disabled>Archive</:item>
        <:submenu label="More">
          <ContextMenu.context_menu_item phx-click="copy">Copy</ContextMenu.context_menu_item>
        </:submenu>
      </ContextMenu.context_menu>
      """)

    assert menu =~ ~s(phx-hook="Menu")
    assert context =~ ~s(phx-hook="ContextMenu")

    for html <- [menu, context] do
      assert html =~ ~s(data-on-open-change="opened")
      assert html =~ ~r/role="menuitemcheckbox"[^>]*aria-checked="true"/
      assert html =~ ~r/role="menuitemradio"[^>]*aria-checked="false"/
      assert html =~ ~s(data-on-change="wrap")
      assert html =~ ~s(data-on-change="resize")
      assert html =~ ~s(role="separator")
      assert html =~ ~s(href="/help")
      assert html =~ ~s(phx-click="copy")
      assert html =~ "data-disabled"
      assert html =~ ~s(aria-haspopup="menu")
    end
  end

  test "nested groups expose accessible names and keep the host event on the item" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Menu.menu id="display">
        <:trigger>Display</:trigger>
        <Menu.menu_group id="layout" label="Layout">
          <Menu.menu_checkbox checked on_change="toggle">Show details</Menu.menu_checkbox>
          <Menu.menu_separator />
          <Menu.menu_radio_group id="view" label="View">
            <Menu.menu_radio name="view" value="rows" checked>Rows</Menu.menu_radio>
            <Menu.menu_radio name="view" value="grid">Grid</Menu.menu_radio>
          </Menu.menu_radio_group>
        </Menu.menu_group>
        <Menu.menu_submenu id="export" label="Export">
          <Menu.menu_link href="/csv">Download</Menu.menu_link>
          <Menu.menu_item phx-click="schedule">Schedule</Menu.menu_item>
        </Menu.menu_submenu>
      </Menu.menu>
      """)

    assert_groups(html)
  end

  test "the context menu can render the same groups without a second menu hook" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <ContextMenu.context_menu id="display">
        <:trigger><button>Display</button></:trigger>
        <ContextMenu.context_menu_group id="layout" label="Layout">
          <ContextMenu.context_menu_checkbox checked on_change="toggle">
            Show details
          </ContextMenu.context_menu_checkbox>
          <ContextMenu.context_menu_separator />
          <ContextMenu.context_menu_radio_group id="view" label="View">
            <ContextMenu.context_menu_radio name="view" value="rows" checked>
              Rows
            </ContextMenu.context_menu_radio>
            <ContextMenu.context_menu_radio name="view" value="grid">
              Grid
            </ContextMenu.context_menu_radio>
          </ContextMenu.context_menu_radio_group>
        </ContextMenu.context_menu_group>
        <ContextMenu.context_menu_submenu id="export" label="Export">
          <ContextMenu.context_menu_link href="/csv">Download</ContextMenu.context_menu_link>
          <ContextMenu.context_menu_item phx-click="schedule">Schedule</ContextMenu.context_menu_item>
        </ContextMenu.context_menu_submenu>
      </ContextMenu.context_menu>
      """)

    assert_groups(html)
  end

  defp assert_groups(html) do
    assert length(Regex.scan(~r/phx-hook=/, html)) == 1

    for id <- ~w(layout view) do
      assert html =~ ~s(aria-labelledby="#{id}-label")
      assert html =~ ~s(id="#{id}-label")
    end

    assert length(Regex.scan(~r/role="menuitemradio"/, html)) == 2
    assert length(Regex.scan(~r/aria-checked="true"/, html)) == 2
    assert html =~ ~s(data-on-change="toggle")
    assert html =~ ~s(href="/csv")
    assert html =~ ~s(phx-click="schedule")
  end
end
