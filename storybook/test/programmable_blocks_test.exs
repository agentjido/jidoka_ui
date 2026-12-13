defmodule JidokaUIStorybook.ProgrammableBlocksTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.ProgrammableBlocksStory, as: Story

  setup do
    {:ok, s} = Story.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    %{s: s}
  end

  defp act(s, action, values \\ %{}) do
    params = %{
      "action_id" => action,
      "region_id" => "workspace",
      "surface_id" => "preview",
      "region_revision" => s.assigns.revision,
      "values" => values
    }

    {:noreply, next} = Story.handle_event("jido_ui.action", params, s)
    next
  end

  test "keep saved rows across pages", %{s: s} do
    fields = %{"title" => "Test the pilot", "status" => "decided", "due_date" => ""}
    s = s |> act("edit", %{"id" => "one"}) |> act("update", %{"fields" => fields})
    s = s |> act("next") |> act("previous")
    assert [%{"title" => "Test the pilot"}] = s.assigns.data["record"]["list"]["rows"]
    assert s.assigns.revision == 5
  end

  test "three previews have separate IDs and one shared event policy", %{s: s} do
    {:noreply, s} = Story.handle_event("compare", %{}, s)

    html =
      Story.render(s.assigns)
      |> Phoenix.LiveViewTest.rendered_to_string()
      |> String.split("<details")
      |> hd()

    ids = Regex.scan(~r/\sid="([^"]+)"/, html) |> Enum.map(&List.last/1)
    assert "blocks-manual" in ids
    assert length(Regex.scan(~r/<h1\b/, html)) == 1
    assert ids == Enum.uniq(ids)
    assert length(Regex.scan(~r{<th scope="row"[^>]*>\s*Choose a pilot\s*</th>}, html)) == 3

    for source <- ~w(manual-preview spark-preview preview) do
      params = %{
        "action_id" => "next",
        "surface_id" => source,
        "region_id" => "workspace",
        "region_revision" => s.assigns.revision,
        "values" => %{}
      }

      {:noreply, next} = Story.handle_event("jido_ui.action", params, s)
      assert next.assigns.notice == "Page changed."
      {:noreply, stale} = Story.handle_event("jido_ui.action", params, next)
      assert stale.assigns.notice =~ "Old"
    end
  end

  test "ignore Phoenix input markers, keep a draft separate from a saved source", %{s: s} do
    params = %{
      "region_id" => "workspace",
      "surface_id" => "preview",
      "region_revision" => 1,
      "node" => "picker",
      "intent" => "change",
      "values" => %{"source_id" => "remote", "model_id" => "small", "_unused_model_id" => ""}
    }

    {:noreply, s} = Story.handle_event("jido_ui.selector", params, s)
    assert s.assigns.data["inference"]["selector"]["model_id"] == "large"
    assert is_nil(s.assigns.saved)
  end

  test "a send failure keeps the draft and a denied action does nothing", %{s: s} do
    {:noreply, s} = Story.handle_event("failure", %{}, s)
    s = act(s, "send", %{"text" => "hello"})
    assert s.assigns.data["chat"]["composer"]["draft"] == "hello"
    {:noreply, other} = Story.handle_event("room", %{}, s)
    assert other.assigns.data["chat"]["composer"]["draft"] == ""
    assert act(other, "send", %{"text" => "late"}).assigns.data == other.assigns.data
    {:noreply, s} = Story.handle_event("room", %{}, other)
    assert s.assigns.data["chat"]["composer"]["draft"] == "hello"
    s = act(s, "send", %{"text" => "hello"})
    assert length(s.assigns.data["chat"]["transcript"]["messages"]) == 2
    {:noreply, denied} = Story.handle_event("permission", %{}, s)
    assert act(denied, "send", %{"text" => "no"}).assigns.data == s.assigns.data
  end

  test "a late completion cannot finish a newer test of the same model", %{s: s} do
    pick = %{"source_id" => "remote", "model_id" => "large"}
    s = s |> act("change", pick) |> act("test", pick)
    old = s.assigns.probe.id

    s =
      s
      |> act("change", %{"source_id" => "local", "model_id" => "small"})
      |> act("change", pick)
      |> act("test", pick)

    current = s.assigns.probe
    assert current.id != old
    {:noreply, next} = Story.handle_event("finish", %{"request" => old, "result" => "ok"}, s)
    assert next.assigns.probe == current
    assert next.assigns.data == s.assigns.data
    {:noreply, denied} = Story.handle_event("permission", %{}, next)

    {:noreply, late} =
      Story.handle_event("finish", %{"request" => current.id, "result" => "ok"}, denied)

    assert is_nil(late.assigns.probe)
    assert late.assigns.data == s.assigns.data
  end

  test "a failed or late test cannot replace the saved source", %{s: s} do
    pick = %{"source_id" => "local", "model_id" => "small"}
    remote = %{"source_id" => "remote", "model_id" => "large"}
    s = s |> act("save", pick) |> act("test", pick)
    old = s.assigns.probe.id
    s = act(s, "change", remote)
    {:noreply, s} = Story.handle_event("finish", %{"result" => "ok", "request" => old}, s)
    assert s.assigns.notice =~ "Ignored"
    s = act(s, "test", remote)

    {:noreply, s} =
      Story.handle_event("finish", %{"request" => s.assigns.probe.id, "result" => "error"}, s)

    assert s.assigns.saved == "local"
    assert s.assigns.notice =~ "failed"
    s = act(s, "test", remote)

    {:noreply, s} =
      Story.handle_event("finish", %{"request" => s.assigns.probe.id, "result" => "ok"}, s)

    assert List.last(s.assigns.data["inference"]["selector"]["sources"])["status"] == "ready"
  end
end
