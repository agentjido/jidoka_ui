defmodule Jidoka.UI.RefinementComponentTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  alias Jidoka.UI.Tokens.Stylesheet
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  setup_all do
    %{
      css: Stylesheet.read(Path.expand("../../priv/static/jidoka_ui.css", __DIR__))
    }
  end

  test "accessibility palettes are accepted and defined in the stylesheet", %{css: css} do
    assigns = %{}

    for palette <- ~w(high-contrast colorblind) do
      assigns = Map.put(assigns, :palette, palette)

      html =
        rendered_to_string(~H"""
        <UI.Theme.scope palette={@palette}>
          <p>Review</p>
        </UI.Theme.scope>
        """)

      assert html =~ ~s(data-jidoka-palette="#{palette}")
      assert css =~ ~s(.jidoka-ui[data-jidoka-palette="#{palette}"])
    end
  end

  test "every status and badge tone has a shape token", %{css: css} do
    for shape <- ~w(neutral info success warning danger running stale incomplete unknown) do
      assert css =~ "--jidoka-shape-#{shape}:"
    end

    for state <- ~w(running warning stale incomplete unknown failed) do
      assert css =~ ~s(.jidoka-status[data-state="#{state}"] { --jidoka-shape:)
    end
  end

  test "surfaces have elevation tokens and floating surfaces use the overlay", %{css: css} do
    for level <- ~w(sunken raised overlay), do: assert(css =~ "--jidoka-elevation-#{level}:")
    assert css =~ "--jidoka-shadow: var(--jidoka-elevation-overlay);"
  end

  test "audit events show their kind on the rail and can be condensed" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Activity.timeline>
        <UI.Activity.audit_event kind="retry" condensed title="Retried fetch" time="09:13" />
        <UI.Activity.timeline_break label="Yesterday" />
        <UI.Activity.audit_event title="Saved inventory" time="08:53" />
      </UI.Activity.timeline>
      """)

    assert html =~ ~s(data-kind="retry")
    assert html =~ "data-condensed"
    assert html =~ ~s(<span class="jidoka-audit-event__badge" aria-hidden="true">)
    assert html =~ ~r/<li class="jidoka-timeline__break\s*">\s*Yesterday/
    assert length(Regex.scan(~r/jidoka-audit-event__badge/, html)) == 1
  end

  test "empty states render a visual only in the panel variant" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Feedback.empty_state
        title="No cases yet"
        description="A case opens when an agent flags a release."
      >
        <:visual><svg class="inbox" /></:visual>
        <:actions><UI.Button.button>Set up a watch</UI.Button.button></:actions>
      </UI.Feedback.empty_state>
      <UI.Feedback.empty_state title="None" variant="inline">
        <:visual><svg class="hidden-visual" /></:visual>
      </UI.Feedback.empty_state>
      """)

    assert html =~ ~s(data-part="indicator" aria-hidden="true")
    assert html =~ "inbox"
    refute html =~ "hidden-visual"
  end

  test "data tables mark number columns and pass density to the scroll region" do
    assigns = %{rows: [%{name: "Scan", findings: 3}]}

    html =
      rendered_to_string(~H"""
      <UI.Table.data_table label="Checks" rows={@rows} density="compact">
        <:col :let={{_id, row}} label="Check" row_header>{row.name}</:col>
        <:col :let={{_id, row}} label="Findings" type="number">{row.findings}</:col>
      </UI.Table.data_table>
      """)

    assert html =~ ~r/class="jidoka-table-scroll\s*"[^>]*data-density="compact"/
    assert html =~ ~r/<th role="columnheader" scope="col" data-type="number"/
    assert html =~ ~r/<td data-type="number">\s*3\s*<\/td>/
  end

  test "agent messages carry an AI label, numbered citations, and provenance" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Chat.message id="m1" author="Release agent" generated>
        See the <UI.Content.citation href="#scan" index={1}>scan output</UI.Content.citation>.
        <:details>
          <UI.Content.provenance>
            <:fact label="Tools">dependency_scan</:fact>
            <:actions><UI.Button.button>Mark reviewed</UI.Button.button></:actions>
          </UI.Content.provenance>
        </:details>
      </UI.Chat.message>
      <UI.Content.provenance reviewed_by="Mike H." />
      """)

    assert html =~ "data-generated"
    assert html =~ ~r/class="jidoka-ai-label\s*"/
    assert html =~ "Written by an agent"
    assert html =~ ~s(data-index="1")
    assert html =~ "Not reviewed"
    assert html =~ "How this was made"
    assert html =~ "<dt>Tools</dt>"
    assert html =~ "Reviewed by Mike H."
  end
end
