defmodule Jidoka.UI.ComponentRefinementCTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  defp tags(html, needles) do
    Regex.scan(~r/<[a-z][^>]*>/s, html)
    |> List.flatten()
    |> Enum.filter(fn tag -> Enum.all?(needles, &String.contains?(tag, &1)) end)
  end

  @css Jidoka.UI.Tokens.Stylesheet.read("priv/static/jidoka_ui.css")

  test "C1: icon buttons take their name from a visible tooltip; split and stable buttons" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Button.icon_button id="b" icon="copy" label="Copy run ID" shortcut="C" />
      <UI.Button.split id="s" label="Deploy" on_click="deploy" on_select="opt">
        <:item value="canary">Canary</:item>
      </UI.Button.split>
      <UI.Button.button stable loading>Run</UI.Button.button>
      """)

    assert [_] = tags(html, [~s(id="b"), ~s(aria-labelledby="b-tip"), ~s(aria-keyshortcuts="C")])
    assert html =~ ~s(<span id="b-tip" role="tooltip" class="jidoka-tooltip">)

    assert [_] =
             tags(html, [
               ~s(phx-click="opt"),
               ~s(phx-value-value="canary"),
               ~s( value="canary"),
               ~s(role="menuitem")
             ])

    assert [_] = tags(html, [~s(data-stable="true"), ~s(aria-busy="true")])
    assert @css =~ ~s[.jidoka-icon-button-wrap:is(:hover, :focus-within) > .jidoka-tooltip]
  end

  test "C2: weights, counters with full text, removable labels" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Badge.badge tone="danger" weight="solid">Failed</UI.Badge.badge>
      <UI.Badge.counter count={140} label="errors" />
      <UI.Badge.label value="prod" text="env: prod" on_remove="rm" />
      """)

    assert html =~ ~s(data-weight="solid")
    assert html =~ ~s(<span aria-hidden="true">99+</span>)
    assert html =~ "140 errors"

    assert [_] =
             tags(html, [
               ~s(aria-label="Remove env: prod"),
               ~s(phx-value-value="prod"),
               ~s( value="prod")
             ])
  end

  test "C3 and C4: optional mark, summary focus, adorned input, counter in the description" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Controls.validation_summary id="v" focus>
        <:error field_id="name">Enter a name.</:error>
      </UI.Controls.validation_summary>
      <UI.Field.input id="name" name="n" label="Notes" value="" optional />
      <UI.Field.input id="q" name="q" label="Find" value="" loading>
        <:leading>@</:leading>
      </UI.Field.input>
      <UI.Field.input id="s" name="s" label="Summary" value="abcdef" counter maxlength="4" />
      """)

    assert html =~ "(optional)"
    assert [_] = tags(html, [~s(id="v-errors"), ~s(tabindex="-1"), "phx-mounted"])
    assert html =~ ~s(href="#name")
    assert html =~ "jidoka-input-adorned"
    assert html =~ "jidoka-input-adorned__loader"
    assert [_] = tags(html, [~s(id="s"), "s-count"])
    assert html =~ "6 of 4 characters"
    assert html =~ ~s(data-over="true")
  end

  test "C5: the combobox has an async loading status row" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Controls.combobox id="tools" name="t" label="Tools" multiple loading>
        <:option value="a" group="Web">a</:option>
      </UI.Controls.combobox>
      """)

    assert [_] = tags(html, [~s(role="status"), ~s(data-loading="true")])
    assert html =~ "Loading options"
  end

  test "C6: hidden columns, expansion rows, row menus, column menu" do
    assigns = %{rows: [%{id: "r1", a: "A", b: "B"}, %{id: "r2", a: "C", b: "D"}]}

    html =
      rendered_to_string(~H"""
      <UI.Table.data_table
        label="Runs"
        rows={@rows}
        row_id={& &1.id}
        hidden_columns={["b"]}
        resizable
        row_expanded={&(&1.id == "r2")}
        on_expand="toggle"
      >
        <:col :let={{_id, r}} label="A" key="a">{r.a}</:col>
        <:col :let={{_id, r}} label="B" key="b">{r.b}</:col>
        <:action :let={{_id, r}}>
          <UI.Table.row_menu
            id={"m-#{r.id}"}
            label={"Actions for #{r.id}"}
            row_id={r.id}
            on_select="act"
          >
            <:item value="retry">Retry</:item>
          </UI.Table.row_menu>
        </:action>
        <:expansion :let={{_id, r}}>Detail {r.id}</:expansion>
      </UI.Table.data_table>
      <UI.Table.column_menu
        id="cols"
        columns={[{"A", "a"}, {"B", "b"}]}
        hidden={["b"]}
        on_change="cols"
      />
      """)

    refute html =~ "<th scope=\"col\">B"
    assert html =~ ~s(data-resizable="true")
    assert [_] = tags(html, [~s(aria-expanded="true"), ~s(aria-controls="r2-expansion")])
    assert [collapsed] = tags(html, [~s(aria-expanded="false"), ~s(phx-value-id="r1")])
    refute collapsed =~ "aria-controls"
    assert html =~ ~s(<tr id="r2-expansion" class="jidoka-table__expansion">)
    assert html =~ ~s(<td colspan="3">)
    assert html =~ "Detail r2"
    refute html =~ "Detail r1"

    assert [_] =
             tags(html, [~s(phx-value-id="r1"), ~s(phx-value-value="retry"), ~s( value="retry")])

    assert [_] = tags(html, [~s(type="checkbox"), ~s(value="a"), "checked"])
    assert [] = tags(html, [~s(type="checkbox"), ~s(value="b"), "checked"])
  end

  test "C7: the file tree has type-ahead, the selected path, and change marks in text" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Files.file_tree
        id="ft"
        label="Files"
        selected_path={["lib", "a.ex"]}
        nodes={[
          %{label: "a.ex", value: "a.ex", kind: "file", change: "added"},
          %{label: "deps", value: "deps", has_children: true}
        ]}
      />
      """)

    assert html =~ ~s(phx-hook="JidokaTypeahead")
    assert html =~ ~s(aria-current="location")
    assert html =~ "Added by agent"
    assert html =~ ~s(role="tree")
  end

  test "C7: folders, known file types, and other files have their own mark" do
    assigns = %{
      nodes: [
        %{label: "lib", value: "lib", children: [%{label: "APP.EX", value: "app"}]},
        %{label: "empty", value: "empty", kind: "folder"},
        %{label: "page.html.heex", value: "page", kind: "file"},
        %{label: "LICENSE", value: "license", kind: "file"}
      ]
    }

    html = rendered_to_string(~H|<UI.Files.file_tree id="ft" label="Files" nodes={@nodes} />|)

    assert length(tags(html, [~s(data-icon="folder")])) == 2
    assert length(tags(html, [~s(data-icon="file")])) == 1
    assert length(tags(html, ["jidoka-file-tree__type", ~s(aria-hidden="true")])) == 2
    assert html =~ ">EX</span>"
    assert html =~ ">HX</span>"
  end

  test "C8: scopes, recent first, shortcut hints, and nested commands" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Command.palette
        id="cmd"
        on_select="go"
        scopes={[{"All", "all"}, {"Runs", "runs"}]}
        scope="runs"
        on_scope="scope"
      >
        <:action value="b" label="Bravo" keys="G B" />
        <:action value="a" label="Alpha" recent />
        <:action value="n" label="Nested" nested />
      </UI.Command.palette>
      """)

    assert [_] = tags(html, [~s(aria-pressed="true"), ~s(phx-value-scope="runs")])
    [alpha, bravo] = Enum.map(["Alpha", "Bravo"], &(:binary.match(html, &1) |> elem(0)))
    assert alpha < bravo
    assert html =~ "Recent"
    assert html =~ ~s(<kbd class="jidoka-kbd">G</kbd>)
    assert html =~ ", opens more commands"
  end

  test "C9: the toast region can be assertive and toasts carry one action" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Feedback.toast_region id="t" urgency="assertive" limit={2}>
        <:toast title="Failed" action="Retry" on_action="retry" value="r1" duration={0}>Timeout</:toast>
      </UI.Feedback.toast_region>
      """)

    assert html =~ ~s(aria-live="assertive")
    assert html =~ ~s(data-limit="2")
    assert html =~ ~s(data-duration="0")
    assert [_] = tags(html, [~s(phx-click="retry"), ~s(phx-value-id="r1")])
  end

  test "C10: dialog sizes, the sheet, and type-to-confirm" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Overlay.dialog id="d" size="large"><:title>T</:title>Body</UI.Overlay.dialog>
      <UI.Overlay.sheet id="sh"><:title>Run</:title>Body</UI.Overlay.sheet>
      <UI.Overlay.confirm_dialog
        id="c"
        target="prod.db (v1)"
        action="Delete"
        effect="Final."
        on_confirm="del"
      />
      """)

    assert html =~ ~s(data-size="large")
    assert html =~ "jidoka-sheet__popup"
    assert html =~ ~S[pattern="prod\.db \(v1\)"]
    assert [_] = tags(html, [~s(name="confirmation"), "required"])
    assert [_] = tags(html, [~s(type="submit"), ~s(form="c-form")])
  end

  test "C11 and C12: skeleton shapes with delay, load newer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Feedback.skeleton shape="table" lines={4} delay />
      <UI.Feedback.load_more id="n" direction="newer" count={12} noun="signals" on_load="load" />
      <UI.Feedback.load_more id="o" on_load="load" done />
      """)

    assert [_] =
             tags(html, [
               ~s(data-shape="table"),
               ~s(data-delay="true"),
               "--jidoka-skeleton-lines: 4"
             ])

    assert html =~ "Show 12 newer signals"
    assert html =~ ~s(phx-value-direction="newer")
    assert html =~ "No more items."
    assert @css =~ "@keyframes jidoka-skeleton-show"
  end

  test "C13: lazy tabs render only the active panel and counters name what they count" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Navigation.tabs id="tb" value="b" lazy>
        <:tab value="a" label="A">Panel A</:tab>
        <:tab value="b" label="B" count={3} count_label="spans">Panel B</:tab>
      </UI.Navigation.tabs>
      """)

    refute html =~ "Panel A"
    assert html =~ "Panel B"
    assert html =~ "3 spans"
  end

  test "C14: code view numbers, highlights, and diff marks" do
    assigns = %{code: "a\n+b\n-c"}

    html =
      rendered_to_string(~H"""
      <UI.Content.code_view
        id="cv"
        label="a.ex"
        start={10}
        highlight={[11]}
        diff
        on_wrap="wrap"
        code={@code}
      />
      """)

    assert html =~ ~s(<td class="jidoka-code-view__number" aria-hidden="true">12</td>)
    assert html =~ ~s(data-highlight="true")
    assert html =~ "Added: "
    assert html =~ "Removed: "
    assert [_] = tags(html, [~s(aria-pressed="false"), ~s(phx-value-wrap="true")])
    assert html =~ ~s(phx-hook="JidokaCopy")
  end

  test "C15: the shortcut help groups keys and has the ? hook" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Overlay.shortcut_help id="sh">
        <:shortcut keys={["Ctrl", "K"]}>Palette</:shortcut>
        <:shortcut keys={["J"]} group="Runs">Next</:shortcut>
      </UI.Overlay.shortcut_help>
      """)

    assert html =~ ~s(phx-hook="JidokaShortcutHelp")
    assert html =~ "<h3>General</h3>"
    assert html =~ "<h3>Runs</h3>"
    assert html =~ ~s(<kbd class="jidoka-kbd">Ctrl</kbd>)
  end

  test "the new hooks are registered" do
    hooks = File.read!("priv/static/jidoka_ui/hooks.js")
    assert hooks =~ "JidokaTypeahead,"
    assert hooks =~ "JidokaShortcutHelp,"
  end
end
