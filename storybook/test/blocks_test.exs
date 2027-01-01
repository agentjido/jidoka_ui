defmodule JidokaUIStorybook.BlocksTest do
  use ExUnit.Case, async: true
  alias JidokaUIStorybook.Demo.InferencePicker
  alias Jidoka.UI.Inference

  defp socket,
    do: %Phoenix.LiveView.Socket{
      assigns: %{__changed__: %{}, flash: %{}},
      private: %{live_temp: %{}, lifecycle: %Phoenix.LiveView.Lifecycle{}}
    }

  defp start(story) do
    {:ok, socket} = story.mount(%{}, %{}, socket())
    {story, socket}
  end

  test "a failed file post keeps its key and duplicate sends and late answers have no effect" do
    {story, s} = start(JidokaUIStorybook.SmallRoomStory)
    room = %{"room" => "release"}
    post = %{"post" => Map.merge(room, %{"text" => "", "retry" => "1"})}
    {:noreply, s} = story.handle_event("attach", room, s)
    {:noreply, s} = story.handle_event("fail", room, s)
    {:noreply, s} = story.handle_event("post", post, s)

    assert %{attached: true, retry: 1, error: "Delivery failed." <> _} =
             s.assigns.rooms["release"]

    {:noreply, s} = story.handle_event("post", post, s)
    assert %{attached: false, retry: 2, turn: 1} = s.assigns.rooms["release"]
    assert {:noreply, ^s} = story.handle_event("post", post, s)
    assert s.assigns.rooms["help"].retry == 1
    stop = Map.merge(room, %{"turn" => "1", "agent" => "assistant"})
    assert {:noreply, ^s} = story.handle_event("stop-reply", %{stop | "agent" => "other"}, s)
    {:noreply, s} = story.handle_event("stop-reply", stop, s)
    assert s.assigns.rooms["release"].turn == nil
    assert {:noreply, ^s} = story.handle_event("stop-reply", stop, s)
    assert {:noreply, ^s} = story.handle_info({:answer, "release", 1}, s)
    {:noreply, s} = story.handle_event("close", room, s)
    assert {:noreply, ^s} = story.handle_event("attach", room, s)
  end

  test "only the current choice can complete and a stale choice cannot overwrite it" do
    {story, s} = start(JidokaUIStorybook.ChoiceCardStory)
    answer = %{"message" => "release", "option" => "full"}
    {:noreply, s} = story.handle_event("example", %{"state" => "fail"}, s)
    {:noreply, s} = story.handle_event("respond-to-card", answer, s)
    old = s.assigns.pending
    assert {:noreply, ^s} = story.handle_event("respond-to-card", answer, s)
    {:noreply, s} = story.handle_info({:confirmed, old, "Full change list"}, s)
    assert s.assigns.error
    {:noreply, s} = story.handle_event("example", %{"state" => "conflict"}, s)
    {:noreply, s} = story.handle_event("respond-to-card", answer, s)
    assert {:noreply, ^s} = story.handle_info({:confirmed, old, "Full change list"}, s)
    {:noreply, s} = story.handle_info({:confirmed, s.assigns.pending, "Full change list"}, s)
    assert s.assigns.selected == "Short summary"
    assert {:noreply, ^s} = story.handle_event("respond-to-card", answer, s)
    {:noreply, s} = story.handle_event("example", %{"state" => "denied"}, s)
    assert {:noreply, ^s} = story.handle_event("respond-to-card", answer, s)
  end

  test "a custom color preview keeps the draft when the typography changes" do
    {story, s} = start(JidokaUIStorybook.AppearanceEditorStory)
    params = %{"mode" => "dark", "density" => "default", "typography" => "compact"}
    assert {:noreply, next} = story.handle_event("view", params, s)
    assert next.assigns.draft == s.assigns.draft
    assert next.assigns.typography == "compact"
    assert next.assigns.density == "default"

    assert {:noreply, ^next} =
             story.handle_event("view", %{params | "typography" => "tiny"}, next)
  end

  test "the preview draft survives a picker toggle and can be cleared" do
    {story, s} = start(JidokaUIStorybook.AppearanceEditorStory)
    {:noreply, s} = story.handle_event("draft", %{"draft" => "Keep this"}, s)
    {:noreply, s} = story.handle_event("picker", %{}, s)
    {:noreply, s} = story.handle_event("studio", %{}, s)
    assert s.assigns.sample == "Keep this"
    {:noreply, s} = story.handle_event("clear-draft", %{}, s)
    assert s.assigns.sample == ""
  end

  test "a bad edit or another tab's write preserves the preview until cancel" do
    {story, s} = start(JidokaUIStorybook.AppearanceEditorStory)
    saved = s.assigns.preview
    {:noreply, s} = story.handle_event("studio", %{}, s)
    preview = s.assigns.preview
    assert {:ok, ^preview} = Jidoka.UI.Theme.validate(preview)
    bad = put_in(preview, ["dark", "on-accent"], "#000000")
    {:noreply, s} = story.handle_event("save", %{"theme" => bad}, s)
    assert s.assigns.error
    assert s.assigns.preview == preview

    {:noreply, s} =
      story.handle_event("load", %{"json" => Jason.encode!(saved), "state" => "conflict"}, s)

    assert s.assigns.preview == preview
    assert s.assigns.notice =~ "changed"
    {:noreply, s} = story.handle_event("cancel", %{}, s)
    assert s.assigns.preview == saved
    refute s.assigns.error
  end

  test "a delayed inference result cannot cross a picker or survive A to B to A" do
    {:ok, s} = InferencePicker.mount(socket())
    draft = %{"source_id" => "local:ollama", "model_id" => "qwen3:8b"}
    {:ok, selection} = Inference.selection(s.assigns.sources, draft)
    request = make_ref()

    s =
      Phoenix.Component.assign(s,
        draft: draft,
        form_name: "first",
        busy: :test,
        pending_test: {request, 0, selection}
      )

    result = {:ok, %{status: :passed}}
    assert {:noreply, ^s} = InferencePicker.handle_async({:test, make_ref()}, result, s)
    other = %{"second" => %{"source_id" => "api:openai"}}
    assert {:noreply, ^s} = InferencePicker.handle_event("change-inference-source", other, s)

    {:noreply, s} =
      InferencePicker.handle_event(
        "change-inference-source",
        %{"first" => %{draft | "model_id" => "gemma3:4b"}},
        s
      )

    {:noreply, s} =
      InferencePicker.handle_event("change-inference-source", %{"first" => draft}, s)

    assert s.assigns.draft == draft
    {:noreply, s} = InferencePicker.handle_async({:test, request}, result, s)
    refute s.assigns.test_result
    refute s.assigns.busy
  end
end
