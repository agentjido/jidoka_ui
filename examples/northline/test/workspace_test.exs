defmodule Northline.WorkspaceTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint Northline.Endpoint

  test "the host serves the same stylesheet and hooks that the workspace loads" do
    html = build_conn() |> get("/") |> html_response(200)
    assert html =~ ~s(href="/ui/jidoka_ui.css")
    assert html =~ ~s(src="/assets/app.js")
    assert get_asset("/ui/jidoka_ui.css") =~ "@import"
    assert get_asset("/assets/app.js") =~ "/ui/jidoka_ui/hooks.js"
    assert get_asset("/ui/jidoka_ui/hooks.js") =~ "export"
  end

  test "every sidebar destination renders a workspace with a main landmark" do
    for {_group, _page, path, title, _icon} <- Northline.Fixtures.pages() do
      {:ok, view, _html} = live(build_conn(), path)
      assert has_element?(view, "#northline-workspace main#main-content"), path
      assert has_element?(view, "#workspace-navigation a[href='#{path}']", title), path
    end
  end

  test "appearance follows a LiveView navigation and resets on a new connection" do
    {:ok, view, _} = live(build_conn(), "/settings/appearance")
    appearance = %{mode: "dark", palette: "forest", density: "compact"}
    view |> form("#appearance-form", appearance: appearance) |> render_change()
    assert has_element?(view, "[role=status]", "Dark mode")
    view |> element("a", "Open Products") |> render_click()
    assert_patch(view, "/products")

    assert has_element?(
             view,
             "#northline-workspace[data-jidoka-theme=dark][data-jidoka-palette=forest][data-jidoka-density=compact]"
           )

    {:ok, fresh, _} = live(build_conn(), "/products")

    assert has_element?(
             fresh,
             "#northline-workspace[data-jidoka-theme=system][data-jidoka-palette=standard]"
           )
  end

  test "a product can be corrected, archived and restored through the collection" do
    {:ok, view, _} = live(build_conn(), "/products")
    view |> element("#add-product") |> render_click()
    draft = %{name: "  ", category: "Lighting", stock: "12", price: "18.50"}
    view |> form("#product-form", product: draft) |> render_submit()
    assert has_element?(view, "#product-form", "Enter a product name")
    assert has_element?(view, "#product-form input[name='product[stock]'][value='12']")

    view |> form("#product-form", product: %{name: "Trail lantern"}) |> render_submit()
    refute has_element?(view, "#product-form")
    assert has_element?(view, "tbody tr", "Trail lantern")
    view |> element("input[aria-label='Select Trail lantern']") |> render_click()
    view |> element("button", "Archive selected") |> render_click()
    view |> element("button", "Archive products") |> render_click()
    refute has_element?(view, "tbody tr", "Trail lantern")

    view
    |> form("#record-filters", filter: %{status: "Archived", query: "lantern"})
    |> render_change()

    view |> element("tbody button", "Trail lantern") |> render_click()
    view |> element("button", "Restore product") |> render_click()

    view
    |> form("#record-filters", filter: %{status: "Current", query: "lantern"})
    |> render_change()

    assert has_element?(view, "tbody tr", "Trail lantern")
  end

  test "the order opens its ticket and records a valid reply in activity" do
    {:ok, view, _} = live(build_conn(), "/orders/NL-2048")
    view |> element("a[href='/support/TK-081']") |> render_click()
    assert_patch(view, "/support/TK-081")
    view |> form("#ticket-reply", reply: %{body: "  "}) |> render_submit()
    assert has_element?(view, "#ticket-reply", "Enter a reply before you save.")
    view |> form("#ticket-reply", reply: %{body: "Second shipment confirmed."}) |> render_submit()
    assert has_element?(view, "#main-content", "Second shipment confirmed.")
    view |> element("#workspace-navigation a[href='/activity']") |> render_click()
    assert_patch(view, "/activity")
    assert has_element?(view, "#main-content", "Ticket reply saved")
  end

  test "standalone notices return their HTTP status without starting LiveView" do
    for {path, status, title} <- [
          {"/errors/404", 404, "Page not found"},
          {"/errors/500", 500, "Server error"},
          {"/maintenance", 503, "Scheduled maintenance"}
        ] do
      conn = get(build_conn(), path)
      html = html_response(conn, status)
      assert html =~ "<h1>#{title}</h1>"
      assert Plug.Conn.get_resp_header(conn, "cache-control") == ["no-store"]
      refute html =~ "/assets/app.js"
    end
  end

  defp get_asset(path), do: build_conn() |> get(path) |> response(200)
end
