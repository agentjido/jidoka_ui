defmodule Jidoka.UI.AgenticPatternsTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp tags(html, needles) do
    Regex.scan(~r/<[a-z][^>]*>/s, html)
    |> List.flatten()
    |> Enum.filter(fn tag -> Enum.all?(needles, &String.contains?(tag, &1)) end)
  end

  describe "agents" do
    test "A1 and A2: the card names the model, owner, and state in text" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Agent.card
          id="ag"
          name="Release agent"
          model="m1"
          owner="Platform"
          state="tool"
          state_detail="web.fetch"
          tools={["web.fetch"]}
          navigate="/agents/1"
        />
        <UI.Agent.presence state="waiting" live />
        """)

      assert html =~ ~s(aria-labelledby="ag-name")
      assert html =~ ~s(href="/agents/1")
      assert html =~ "Running a tool"
      assert html =~ ": web.fetch"
      assert html =~ "<dt>Owner</dt>"
      assert [_] = tags(html, [~s(data-state="waiting"), ~s(role="status")])
      assert map_size(UI.Agent.states()) == 7
    end

    test "A3: access levels are text and the budget states its period" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Agent.capability_sheet
          id="cs"
          agent="A"
          tools={[%{name: "fs.read", access: "read"}, %{name: "secrets", access: "admin"}]}
          budget={%{used: 3, limit: 10, unit: "USD"}}
          limits={[{"Timeout", "5 minutes"}]}
        />
        """)

      assert html =~ "What A may do"
      assert [_] = tags(html, [~s(role="region"), ~s(tabindex="0"), ~s(aria-label="Tools for A")])
      assert html =~ ~s(data-access="admin">Admin)
      assert html =~ "3 of 10 USD each day"
      assert html =~ "5 minutes"
    end

    test "A4: the editor counts changes and saves a new version" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Agent.config_editor
          id="cfg"
          version={7}
          on_submit="save"
          models={[{"M1", "m1"}, {"M2", "m2"}]}
          model="m2"
          tools={[{"a", "a", true}, {"b", "b", false}]}
          changes={[{"Model", "m1", "m2"}]}
        />
        <UI.Agent.config_editor id="cfg2" version={1} on_submit="save" />
        """)

      assert html =~ "1 change from version 7"

      assert [_] =
               tags(html, [
                 ~s(role="region"),
                 ~s(tabindex="0"),
                 ~s(aria-label="1 change from version 7")
               ])

      assert html =~ "Save as version 8"
      assert [_] = tags(html, [~s(value="m2"), "selected"])
      assert [_] = tags(html, [~s(type="checkbox"), ~s(value="a"), "checked"])
      assert html =~ "No changes from version 1"
      assert [_] = tags(html, [~s(type="submit"), "disabled"])
    end

    test "A5: the owner is marked and the handoff can be accepted" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Agent.roster
          id="r"
          on_accept="accept"
          participants={[%{id: "1", name: "A", owner: true}, %{id: "2", name: "B", kind: "person"}]}
          handoff={%{from: "A", to: "B", summary: "Done", open_items: ["x"]}}
        />
        """)

      assert html =~ ~s(aria-current="true")
      assert html =~ "Owns the task"
      assert html =~ "Handoff from A to B"
      assert [_] = tags(html, [~s(phx-click="accept"), ~s(phx-value-item_id="r")])
    end
  end

  describe "operations" do
    test "O1: totals, chart, and formatted numbers" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Operations.usage_summary
          id="u"
          period="Last 7 days"
          rows={[
            %{name: "A", tokens: 1_240_000, cost: 18.6, p50_ms: 1, p95_ms: 2, errors: 2, runs: 100},
            %{name: "B", tokens: 10, cost: 1.0, p50_ms: 1, p95_ms: 2, errors: 0, runs: 100}
          ]}
        />
        """)

      assert html =~ "1,240,010"
      assert html =~ "19.60"
      assert html =~ "1.0%"
      assert html =~ ~s(data-warn="true")
    end

    test "O2: the meter warns before the stop and says what happens" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Operations.budget_meter id="b1" label="Budget" used={5} limit={20} />
        <UI.Operations.budget_meter id="b2" label="Budget" used={17} limit={20} on_raise="raise" />
        <UI.Operations.budget_meter id="b3" label="Budget" used={25} limit={20} />
        """)

      assert html =~ ~s(data-level="ok")
      assert html =~ ~s(data-level="warning")
      assert html =~ "85% used."
      assert html =~ "Limit reached."
      assert html =~ ~s(aria-valuenow="20")
      assert html =~ ~s(role="meter")
      assert [_] = tags(html, [~s(phx-click="raise")])
    end

    test "O3: the tree counts processes that need attention" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Operations.health_tree
          id="h"
          on_restart="restart"
          processes={[
            %{
              id: "s",
              name: "Sup",
              state: "running",
              children: [%{id: "c", name: "Child", state: "crashed", restarts: 3, last_error: "boom"}]
            }
          ]}
        />
        """)

      assert html =~ "2 processes. 1 need attention."
      assert html =~ ~s(aria-level="2")
      assert html =~ "3 restarts"
      assert html =~ "Last crash:"
      assert [_] = tags(html, [~s(phx-click="restart"), ~s(phx-value-id="c")])
    end

    test "O4: the pause switch is a switch with a name" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Operations.schedule_list
          id="j"
          on_pause="pause"
          jobs={[%{id: "1", name: "Nightly", schedule: "0 2 * * *", next_run: "02:00", paused: true}]}
        />
        """)

      assert [_] =
               tags(html, [
                 ~s(role="switch"),
                 ~s(aria-checked="false"),
                 ~s(aria-label="Nightly active")
               ])

      assert html =~ ~s(phx-value-paused="false")
      assert html =~ "Not run yet"
    end

    test "O5: pass rate, change from baseline, and failed-only filter" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Operations.eval_results
          id="e"
          suite="S"
          baseline_rate={0.75}
          show="failing"
          on_show="show"
          cases={[
            %{id: "1", name: "One", state: "pass"},
            %{id: "2", name: "Two", state: "regressed", trace_href: "#t2"}
          ]}
        />
        """)

      assert html =~ "50%"
      assert html =~ "Down 25 points from the baseline"
      assert [_] = tags(html, [~s(role="region"), ~s(tabindex="0"), ~s(aria-label="Cases in S")])
      refute html =~ ">One<"
      assert html =~ ~s(href="#t2")
      assert [_] = tags(html, [~s(aria-pressed="true"), ~s(phx-value-show="failing")])
    end

    test "O6: reorder has a keyboard path and the ends are disabled" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Operations.model_fallback
          id="m"
          on_move="move"
          on_test="test"
          sources={[
            %{id: "a", name: "A", model: "x", state: "ok"},
            %{id: "b", name: "B", model: "y", state: "failed", kind: "local"}
          ]}
        />
        """)

      assert [_] = tags(html, [~s(aria-label="Move A up"), "disabled"])
      assert [] = tags(html, [~s(aria-label="Move A down"), "disabled"])
      assert [_] = tags(html, [~s(aria-label="Move B down"), "disabled"])
      assert html =~ "Test failed"
      assert html =~ "Local"
    end
  end

  describe "workspace" do
    test "W2: exit codes in text and approval for risky commands" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Workspace.shell_session
          id="sh"
          on_decide="decide"
          commands={[
            %{id: "1", command: "mix test", state: "failed", exit_code: 1, output: "x"},
            %{id: "2", command: "git push", state: "waiting"}
          ]}
        />
        """)

      assert html =~ ~s(role="log")
      assert html =~ "Failed, exit 1"
      assert [_] = tags(html, [~s(phx-value-decision="allow"), ~s(phx-value-id="2")])
      assert [_] = tags(html, [~s(phx-value-decision="deny"), ~s(phx-value-id="2")])
    end

    test "W3: the screenshot has a text alternative and the current step is marked" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Workspace.browser_view
          id="bv"
          url="https://x.test"
          screenshot="/s.png"
          screenshot_alt="The page shows rc-12."
          current={2}
          actions={[
            %{step: 1, kind: "navigate", target: "/"},
            %{step: 2, kind: "type", target: "Title", value: "Hi"}
          ]}
        />
        """)

      assert html =~ ~s(alt="The page shows rc-12.")
      assert html =~ ~s(aria-current="step")
      assert html =~ "Type in"
    end

    test "W4: health in text and reconnect only for unhealthy connectors" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Workspace.connector_list
          id="c"
          on_reconnect="re"
          connectors={[
            %{id: "a", name: "A", kind: "mcp", health: "ok", tools: 1},
            %{id: "b", name: "B", health: "down", scopes: ["repo"]}
          ]}
        />
        """)

      assert html =~ "MCP server"
      assert html =~ "1 tool"
      assert html =~ "Down"
      assert [_] = tags(html, [~s(phx-click="re")])
      assert [_] = tags(html, [~s(phx-value-id="b"), ~s(phx-click="re")])
    end

    test "W5: the graph reads as a list with next steps and branch labels" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Workspace.workflow_canvas
          id="wf"
          label="Flow"
          on_select="pick"
          nodes={[
            %{id: "a", label: "Start", rank: 1, state: "complete", next: ["b"]},
            %{id: "b", label: "Review", rank: 2, state: "waiting", next: [{"a", "changes"}]}
          ]}
        />
        """)

      assert html =~ "2 steps: 1 complete, 1 waiting."
      assert html =~ ~s(href="#wf-b")
      assert html =~ "(changes)"
      assert html =~ ~s(aria-label="Stage 2")
      assert [_] = tags(html, [~s(phx-click="pick"), ~s(phx-value-id="b")])
    end
  end
end
