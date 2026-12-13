defmodule JidokaUIStorybook.ProgrammableTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.ProgrammableStory, as: Story

  test "equivalent previews route once, and reject old or disabled actions" do
    {:ok, s} = Story.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    html = Story.render(s.assigns) |> Phoenix.LiveViewTest.rendered_to_string()

    for text <- ["Release review", "Two files ready.", "<legend>Show</legend>", "jidoka-facts"] do
      assert length(String.split(html |> String.split("<details") |> hd(), text)) == 4
    end

    for id <- ~w(json spark manual) do
      click = %{
        "surface-id" => id,
        "region-id" => "review",
        "region-revision" => "1",
        "action-id" => "inspect"
      }

      {:noreply, updated} = Story.handle_event("jido_ui.action", click, s)
      assert updated.assigns.count == 1
      {:noreply, stale} = Story.handle_event("jido_ui.action", click, updated)
      assert stale.assigns.count == 1
      assert stale.assigns.trace =~ "Stale"
      {:noreply, denied} = Story.handle_event("state", %{"state" => "denied"}, s)

      {:noreply, blocked} =
        Story.handle_event("jido_ui.action", %{click | "region-revision" => "2"}, denied)

      assert blocked.assigns.count == 0
    end
  end
end
