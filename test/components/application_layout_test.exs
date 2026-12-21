defmodule Jidoka.UI.ApplicationLayoutTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]

  alias Jidoka.UI.Chelekom.Button
  alias Jidoka.UI.{Collection, Discussion, Layout, Navigation}

  test "a workspace names each navigation landmark and groups related links" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Layout.shell>
        <:brand>Studio</:brand>
        <:navigation>
          <Navigation.nav label="Account">
            <:item><Navigation.link href="/me">Profile</Navigation.link></:item>
          </Navigation.nav>
        </:navigation>
        <:actions><button>Logout</button></:actions>
        <Layout.workspace>
          <:navigation>
            <Navigation.sidebar label="Project">
              <:header>Current project</:header>
              <:item group="Build" label="Runs" href="/runs" current icon="R" />
              <:item group="Build" label="Logs" href="/logs">12</:item>
              <:item group="Manage" label="Access" href="/access" />
              <:footer>Team</:footer>
            </Navigation.sidebar>
          </:navigation>
          <h1 id="runs">Runs</h1>
          <:rail>
            <Navigation.section_nav id="toc" offset={80}>
              <:item section="runs" label="Runs" />
            </Navigation.section_nav>
          </:rail>
        </Layout.workspace>
        <:footer>Support</:footer>
      </Layout.shell>
      """)

    for label <- ["Account", "Project", "On this page"] do
      assert html =~ ~s(aria-label="#{label}")
    end

    assert length(Regex.scan(~r/jidoka-sidebar__group/, html)) == 2
    assert length(Regex.scan(~r/aria-current="page"/, html)) == 1
    assert html =~ ~s(data-offset="80")
    assert html =~ ~s(href="#runs")
    assert html =~ ~s(id="runs")
    assert html =~ "Logout"
    assert html =~ "Support"
  end

  test "the workbench distinguishes all selected records from the visible selection" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Collection.record_workbench count={12} visible={3}>
        <:filters>
          <Collection.filter_bar label="Filters">
            <Collection.saved_view_picker
              id="picker"
              views={[{"Mine", "mine"}]}
              value="mine"
              on_select="pick"
            />
            <:actions><button>Reset</button></:actions>
          </Collection.filter_bar>
        </:filters>
        <:summary>25 results</:summary>
        <Navigation.pagination id="pages" page={2} total={5} href={&"/records?page=#{&1}"} />
        <:actions><button phx-click="archive">Archive</button></:actions>
      </Collection.record_workbench>
      """)

    assert html =~ ~s(aria-label="Filters")
    assert html =~ ~s(phx-change="pick")
    assert html =~ ~s(name="view")
    assert html =~ ~s(value="mine")
    assert html =~ "25 results"
    assert html =~ ~s(href="/records?page=3")
    assert html =~ ~s(aria-label="Bulk actions")
    assert html =~ "<strong>12</strong>"
    assert html =~ "(3 on this page)"
    assert html =~ ~s(phx-click="archive")
  end

  test "an empty picker is disabled and a single page needs no pagination" do
    html =
      render_component(&Collection.saved_view_picker/1, id: "empty", views: [], on_select: "pick")

    assert html =~ ~r/<select[^>]*disabled/
    refute render_component(&Navigation.pagination/1, page: 1, total: 1) =~ "<nav"
  end

  test "replies keep their own author, timestamp and action target" do
    reply = %{id: "b", author: "Bob", body: "<draft>", at: ~U[2026-07-01 12:00:00Z]}
    assigns = %{comments: [%{id: "a", author: "Ada", body: "Hello", replies: [reply]}]}

    html =
      rendered_to_string(~H"""
      <Layout.split rail_label="Feedback">
        <p>Review</p>
        <:rail>
          <Discussion.thread id="topic" comments={@comments}>
            <:actions :let={comment}><button phx-value-id={comment.id}>Like</button></:actions>
            <:reply><button>Reply</button></:reply>
          </Discussion.thread>
        </:rail>
      </Layout.split>
      """)

    assert html =~ ~s(aria-label="Feedback")

    for id <- ~w(a b) do
      assert html =~ ~s(aria-labelledby="topic-author-#{id}")
      assert html =~ ~s(id="topic-author-#{id}")
      assert html =~ ~s(phx-value-id="#{id}")
    end

    assert html =~ ~s(id="topic-time-b")
    assert html =~ "&lt;draft&gt;"
    assert html =~ "Reply"
  end

  test "a button uses the host's navigation mode and reflects a pending action" do
    for {attr, mode} <- [navigate: "redirect", patch: "patch", href: nil] do
      html = render_component(&Button.button/1, [{attr, "/guide"}, label: "Guide", loading: true])
      assert html =~ ~s(href="/guide")
      assert html =~ ~s(aria-busy="true")
      assert html =~ ~s(aria-disabled="true")

      if mode,
        do: assert(html =~ ~s(data-phx-link="#{mode}")),
        else: refute(html =~ "data-phx-link")
    end
  end
end
