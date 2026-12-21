defmodule Jidoka.UI.NavigationControlsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
  alias Jidoka.UI.Chelekom.{Accordion, Breadcrumb, Carousel, Drawer, Pagination, Stepper, Toolbar}
  alias Jidoka.UI.Chelekom.{OverflowList, Scroller}

  test "a scrollable list exposes named controls and a minimum number of visible items" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Scroller.scroller id="people" scroll_by={120} prev_label="Previous group" next_label="Next group">
        <OverflowList.overflow_list id="owners" min_visible={1} on_change="resize">
          <:item>Amy</:item>
          <:item>Lee</:item>
        </OverflowList.overflow_list>
      </Scroller.scroller>
      """)

    assert html =~ ~s(aria-label="Previous group")
    assert html =~ ~s(aria-label="Next group")
    assert html =~ ~s(data-scroll-by="120")
    assert html =~ ~s(data-min-visible="1")
    assert html =~ ~s(data-on-change="resize")
    assert html =~ "Amy"
    assert html =~ "Lee"
  end

  test "page windows retain the current page and replace only skipped ranges" do
    assert Pagination.window(5, 1, 1, 1) == [1, 2, 3, 4, 5]
    assert Pagination.window(30, 12, 1, 1) == [1, :ellipsis, 11, 12, 13, :ellipsis, 30]

    for total <- 1..32, page <- 1..total do
      window = Pagination.window(total, page, 1, 1)
      pages = Enum.reject(window, &(&1 == :ellipsis))
      assert pages == Enum.sort(Enum.uniq(pages))
      assert hd(pages) == 1 and List.last(pages) == total
      assert page in pages
      assert length(window) <= 7
    end
  end

  test "links support navigation and the current page cannot submit twice" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Pagination.pagination
        id="pages"
        total={25}
        page={9}
        href={fn p -> "/items?page=#{p}" end}
        show_edges
      />
      """)

    assert html =~ ~s(href="/items?page=8")
    refute html =~ ~s(href="/items?page=9")
    assert html =~ ~r/<button[^>]*aria-current="page"[^>]*disabled/
    assert length(Regex.scan(~r/data-part="ellipsis"/, html)) == 2

    html =
      rendered_to_string(~H"""
      <Pagination.pagination total={6} page={99} on_select="select-page" name="page" show_edges />
      """)

    assert html =~ ~r/aria-label="Page 6"[^>]*aria-current="page"/
    assert html =~ "select-page"
    refute html =~ "href="
  end

  test "a collapsed breadcrumb keeps the parent link and names the current location" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Breadcrumb.breadcrumb id="path" max_items={3} on_expand="expand">
        <:item href="/root">Home</:item>
        <:item href="/tools">Tools</:item>
        <:item href="/issues">Issues</:item>
        <:item current>Issue 42</:item>
      </Breadcrumb.breadcrumb>
      """)

    assert html =~ ~s(href="/root")
    assert html =~ ~s(aria-current="page")
    assert html =~ "Issue 42"
    assert html =~ "expand"
    refute html =~ ~s(href="/tools")
  end

  test "a stepper exposes one current step and protects future actions" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Stepper.stepper id="release" active={1} allow_next={false} on_select="jump">
        <:step label="Prepare" />
        <:step label="Review" description="Read the changes" />
        <:step label="Publish" />
      </Stepper.stepper>
      """)

    assert length(Regex.scan(~r/aria-current="step"/, html)) == 1
    assert html =~ ~s(data-state="current")
    assert html =~ "Read the changes"
    assert html =~ "jump"
    assert html =~ ~s(aria-labelledby="release-label-0")
    refute html =~ ~s(aria-labelledby="release-label-2")
  end

  test "toolbar groups preserve the link destination and label the filter" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Toolbar.toolbar id="tools" aria-label="Record tools">
        <:item group="edit">Save</:item>
        <:item group="edit" disabled>Archive</:item>
        <:item type="separator" />
        <:item type="link" href="/issues">Issues</:item>
        <:item type="input" label="Filter records" placeholder="Filter" />
      </Toolbar.toolbar>
      """)

    assert html =~ ~s(role="toolbar")
    assert html =~ ~s(phx-hook="Toolbar")
    assert html =~ ~s(href="/issues")
    assert html =~ ~s(aria-label="Filter records")
    assert html =~ ~s(role="separator")
    assert html =~ "disabled"
  end

  test "an accordion identifies each controlled panel and keeps the closed content hidden" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Accordion.accordion id="details">
        <:item title="Owner" value="owner" open>Alex</:item>
        <:item title="Notes" value="notes" disabled>Private</:item>
      </Accordion.accordion>
      """)

    panels = Regex.scan(~r/aria-controls="([^"]+)"/, html, capture: :all_but_first)
    assert length(Enum.uniq(panels)) == 2
    for [panel] <- panels, do: assert(html =~ ~s(id="#{panel}"))
    assert html =~ ~s(aria-expanded="true")
    assert html =~ ~s(aria-expanded="false")
    assert html =~ "disabled"
  end

  test "a drawer links its name and description to the dialog" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Drawer.drawer id="review" side="right" on_open_change="toggle">
        <:trigger>Open</:trigger>
        <:title>Review changes</:title>
        <:description>Check every field.</:description>
        Details
        <:close><button type="button">Done</button></:close>
      </Drawer.drawer>
      """)

    assert html =~ ~s(phx-hook="Drawer")
    assert html =~ ~s(role="dialog")
    assert html =~ ~s(aria-labelledby="review-title")
    assert html =~ ~s(id="review-title")
    assert html =~ ~s(aria-describedby="review-desc")
    assert html =~ ~s(id="review-desc")
    assert html =~ "toggle"
  end

  test "hidden carousel slides are inert and only the active slide has a current indicator" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Carousel.carousel id="tour" label="Guide" index={1} show_controls show_indicators>
        <:slide label="Start"><a href="/start">Start</a></:slide>
        <:slide label="Review"><button>Review</button></:slide>
        <:slide label="Finish">Finish</:slide>
      </Carousel.carousel>
      """)

    assert length(Regex.scan(~r/aria-hidden="true"[^>]*\binert\b/, html)) == 2
    assert length(Regex.scan(~r/aria-current="true"/, html)) == 1
    assert html =~ ~s(phx-hook="HeadlessCarousel")
  end
end
