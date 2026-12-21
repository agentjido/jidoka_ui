defmodule Jidoka.UI.AgenticComponentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  # Returns the opening tags that contain every needle, in any attribute order.
  defp tags(html, needles) do
    Regex.scan(~r/<[a-z][^>]*>/s, html)
    |> List.flatten()
    |> Enum.filter(fn tag -> Enum.all?(needles, &String.contains?(tag, &1)) end)
  end

  describe "runs" do
    test "B3: a failed tool call is collapsed by default and offers Retry with its ID" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Run.tool_call id="call-1" name="web.fetch" state="complete" arguments="{}" />
        <UI.Run.tool_call
          id="call-2"
          name="release.publish"
          state="failed"
          error="Timeout"
          attempt={2}
          on_retry="retry"
        />
        """)

      assert html =~ ~r/<details id="call-1" class="jidoka-tool-call[^"]*" data-state="complete">/
      refute html =~ ~r/<details id="call-1"[^>]*\sopen/
      assert html =~ "Attempt 2"
      assert html =~ ~s(phx-click="retry")
      assert html =~ ~s(phx-value-id="call-2")
      assert length(Regex.scan(~r/phx-click="retry"/, html)) == 1
    end

    test "B4: streaming shows Stop, a stopped stream shows Continue, and the state is a live region" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Run.stream_controls id="s1" state="streaming" tokens={12} on_stop="stop" on_continue="go" />
        <UI.Run.stream_controls id="s2" state="stopped" on_stop="stop" on_continue="go" />
        """)

      assert html =~ ~s(role="status" aria-live="polite")
      assert [_] = tags(html, [~s(phx-click="stop"), ~s(phx-value-id="s1")])
      assert [_] = tags(html, [~s(phx-click="go"), ~s(phx-value-id="s2")])
      assert [] = tags(html, [~s(phx-click="go"), ~s(phx-value-id="s1")])
      assert html =~ "The partial result is kept."
    end

    test "B5: the plan marks the current step and names each change" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Run.plan>
          <:step title="One" state="complete" />
          <:step title="Two" state="current" change="revised" />
          <:step title="Three" change="removed" />
        </UI.Run.plan>
        """)

      assert html =~ ~s(aria-current="step")
      assert html =~ "Revised"
      assert html =~ "Removed"
      assert html =~ "In progress"
    end

    test "B1 and B2: run timelines show I/O and traces are tables with bars and numbers" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Run.run_timeline id="run">
          <:step title="Fetch" action="web.fetch" state="complete" duration="1 s" input="a" output="b" />
        </UI.Run.run_timeline>
        <UI.Run.trace_waterfall
          id="trace"
          on_select="pick"
          spans={[
            %{id: "s1", name: "run", depth: 0, start_ms: 0, duration_ms: 100, tokens: "10"},
            %{id: "s2", name: "fetch", depth: 1, start_ms: 50, duration_ms: 50}
          ]}
        />
        """)

      assert html =~ "Input and output"
      assert html =~ ~s(<table id="trace" class="jidoka-table">)
      assert html =~ "--jidoka-trace-start: 50.0%"
      assert html =~ "--jidoka-trace-depth: 1"
      assert html =~ ~s(phx-value-id="s2")
    end

    test "B6–B8: tree states, the signal log role, and directive groups" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Run.tree_view
          label="Tree"
          nodes={[
            %{
              id: "r",
              label: "Root",
              kind: "sequence",
              state: "active",
              children: [%{id: "a", label: "A", state: "failure"}]
            }
          ]}
        />
        <UI.Run.signal_log
          id="log"
          on_filter="filter"
          on_follow_change="follow"
          following
          signals={[%{id: 1, type: "jido.x", source: "/a", time: "09:00"}]}
        />
        <UI.Run.directive_queue
          id="dq"
          on_cancel="cancel"
          on_retry="retry"
          directives={[
            %{id: "d1", kind: "Emit", target: "x", state: "pending"},
            %{id: "d2", kind: "Spawn", target: "y", state: "failed"}
          ]}
        />
        """)

      assert html =~ "Failed"
      assert html =~ ~s(role="log")
      assert html =~ ~s(aria-pressed="true")
      assert html =~ ~s(phx-value-following="false")
      assert [_] = tags(html, [~s(phx-click="cancel"), ~s(phx-value-id="d1")])
      assert [_] = tags(html, [~s(phx-click="retry"), ~s(phx-value-id="d2")])
    end

    test "B9 and B10: comparisons count differences and replay states the step in text" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Run.run_comparison
          id="cmp"
          left={
            %{
              label: "A",
              steps: [
                %{key: 1, title: "Plan", state: "complete"},
                %{key: 2, title: "Run", state: "failed"}
              ]
            }
          }
          right={
            %{
              label: "B",
              steps: [
                %{key: 1, title: "Plan", state: "complete"},
                %{key: 2, title: "Run", state: "complete"}
              ]
            }
          }
        />
        <UI.Run.replay
          id="rp"
          position={2}
          on_seek="seek"
          steps={[%{title: "One"}, %{title: "Two"}, %{title: "Three"}]}
        />
        """)

      assert html =~ "1 of 2 steps differ"
      assert html =~ "Differs"
      assert html =~ ~s(aria-valuetext="Step 2 of 3: Two")
      assert html =~ ~s(phx-value-position="1")
      assert html =~ ~s(phx-value-position="3")
    end
  end

  describe "oversight" do
    test "H1: the request states the scope and a stale revision disables Allow" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Oversight.approval_request
          id="ap"
          agent="Release agent"
          action="publish"
          target="rc-12"
          permission="release.publish"
          effect="Publishes"
          revision={3}
          stale
          on_decide="decide"
        />
        """)

      assert html =~ "Release agent asks to publish"
      assert html =~ "release.publish"
      assert html =~ "The target changed after this request."
      assert [_] = tags(html, [~s(phx-value-decision="once"), " disabled"])
      assert [] = tags(html, [~s(phx-value-decision="deny"), " disabled"])
      assert html =~ ~s(phx-value-revision="3")
    end

    test "H2: stale selections block batch Allow" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Oversight.approval_inbox
          id="in"
          selected={["r2"]}
          on_batch="batch"
          on_select="select"
          requests={[
            %{id: "r1", agent: "A", action: "x", target: "t", age: "1m"},
            %{id: "r2", agent: "B", action: "y", target: "u", age: "2m", stale: true}
          ]}
        />
        """)

      assert html =~ "2 waiting"
      assert html =~ "1 stale"
      assert [_] = tags(html, [~s(phx-value-decision="allow"), " disabled"])
      assert html =~ ~s(phx-change="select")
    end

    test "H3: a choice request uses a fieldset and a legend for the question" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Oversight.input_request
          id="ask"
          agent="A"
          kind="choice"
          question="Which key?"
          options={[{"B", "b"}]}
          on_submit="answer"
        />
        <UI.Oversight.input_request id="ask2" agent="A" question="Name?" on_submit="answer" />
        """)

      assert html =~ ~s(<legend id="ask-question")
      assert html =~ ~s(type="radio" name="answer" value="b")
      assert html =~ ~s(<label for="ask2-answer">Name?</label>)
      assert html =~ ~s(phx-submit="answer")
      assert html =~ ~s(name="item_id" value="ask")
    end

    test "H4–H7: steer, edit before send, undo, and feedback" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Oversight.steer
          id="st"
          agent="Researcher"
          on_steer="steer"
          on_stop="stop"
          on_pause_toggle="pause"
        />
        <UI.Oversight.draft_review
          id="dr"
          title="Reply"
          agent="Writer"
          original="a"
          draft="b"
          on_approve="ok"
        />
        <UI.Oversight.undo_notice id="un" message="Archived 2" remaining="20 seconds" on_undo="undo" />
        <UI.Oversight.undo_notice id="un2" message="Archived 2" on_undo="undo" />
        <UI.Oversight.feedback id="fb" rating="down" on_rate="rate" on_submit="send" />
        """)

      assert html =~ ~s(value="redirect")
      assert html =~ ~s(phx-click="stop")
      assert html =~ "Edited by you"
      assert html =~ "Undo is available for 20 seconds."
      assert html =~ "This action is final."
      assert length(Regex.scan(~r/phx-click="undo"/, html)) == 1
      assert html =~ "What was wrong?"
      assert html =~ ~s(aria-pressed="true")
    end
  end

  describe "evidence" do
    test "E1: sources have IDs that citation markers can target" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Content.citation href="#src-2" index={2}>Key note</UI.Content.citation>
        <UI.Evidence.source_panel
          id="src"
          selected={2}
          sources={[
            %{index: 1, title: "A"},
            %{index: 2, title: "B", excerpt: "Quote", freshness: "stale"}
          ]}
        />
        """)

      assert html =~ ~s(href="#src-2")
      assert html =~ ~s(id="src-2" tabindex="-1" aria-current="true")
      assert html =~ "<blockquote>Quote</blockquote>"
      assert html =~ "Stale"
    end

    test "E2: facts name their freshness and confidence in text" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <dl>
          <UI.Evidence.fact label="Key" freshness="unknown" confidence="low">A</UI.Evidence.fact>
        </dl>
        """)

      assert html =~ "Not checked"
      assert html =~ "Low confidence"
    end

    test "E3–E6: memory, versions, the context meter, and chips" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Evidence.memory_inspector
          id="mem"
          agent="A"
          on_forget="forget"
          memories={[%{id: "m1", text: "Fact", origin: "run 1"}]}
        />
        <UI.Evidence.artifact_versions
          id="av"
          title="Notes"
          selected="v2"
          compare_to="v1"
          versions={[
            %{id: "v2", label: "Version 2", run: "r2"},
            %{id: "v1", label: "Version 1", run: "r1"}
          ]}
          diff={[{:removed, "old"}, {:added, "new"}]}
        />
        <UI.Evidence.context_meter id="cm" limit={1000} parts={[{"System", 100}, {"History", 750}]} />
        <UI.Evidence.context_chips
          id="cc"
          on_scope="scope"
          on_remove="remove"
          items={[%{id: "c1", label: "a.md", scope: "turn"}]}
        />
        """)

      assert html =~ ~s(aria-label="Forget memory: Fact")
      assert html =~ "Changes from Version 1 to Version 2"
      assert html =~ "Removed: "
      assert html =~ "Added: "
      assert html =~ ~s(role="meter")
      assert html =~ "85% full"
      assert html =~ ~s(phx-value-scope="thread")
      assert html =~ ~s(aria-label="Remove a.md")
    end
  end
end
