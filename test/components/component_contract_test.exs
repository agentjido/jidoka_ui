defmodule Jidoka.UI.ComponentContractTest do
  use ExUnit.Case, async: true
  use Phoenix.Component

  alias Jidoka.UI
  alias Phoenix.LiveView.LiveStream
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  test "the button keeps native form and LiveView bindings" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Button.button form="review-form" phx-click="preview" variant="secondary">
        <:start_icon><span class="preview-icon" /></:start_icon>
        Preview
      </UI.Button.button>
      """)

    assert html =~ ~s(type="button")
    assert html =~ ~s(form="review-form")
    assert html =~ ~s(phx-click="preview")
    assert html =~ ~s(data-variant="secondary")
    assert html =~ ~s(data-part="start-icon" aria-hidden="true")
    assert html =~ ~s(data-part="label")
  end

  test "the loading button remains disabled and exposes the loader and label" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Button.button type="submit" loading>
        <:start_icon><span class="save-icon" /></:start_icon>
        Saving changes
      </UI.Button.button>
      """)

    assert html =~ ~s(type="submit")
    assert html =~ ~r/<button\b[^>]*\sdisabled(?:\s|>)/
    assert html =~ ~s(aria-busy="true")
    assert html =~ ~s(data-part="loader")
    refute html =~ ~s(data-part="start-icon")
    assert html =~ "jidoka-button__spinner"
    assert html =~ "Saving changes"
  end

  test "the generated badge forwards the public tone, class, and content" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Badge.badge id="review-status" tone="warning" class="queue-status">
        Needs review
      </UI.Badge.badge>
      <UI.Badge.badge id="repository-mode" dot={false}>Watch only</UI.Badge.badge>
      """)

    assert html =~ ~s(id="review-status")
    assert html =~ ~s(data-tone="warning")
    assert html =~ "jidoka-badge"
    assert html =~ "queue-status"
    assert html =~ "Needs review"
    assert html =~ ~r/<[^>]*id="repository-mode"[^>]*data-dot="false"/
  end

  test "a disclosure gives its summary and body independent attributes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Navigation.disclosure
        id="user-disclosure"
        popup
        summary_attrs={%{"aria-label" => "Open user menu", id: "user-trigger", class: "menu-trigger"}}
        body_class="wide-popup"
      >
        <:summary>MH</:summary>
        <p>Member settings</p>
      </UI.Navigation.disclosure>
      """)

    assert html =~ ~r/<details\b[^>]*id="user-disclosure"/
    assert [summary] = Regex.run(~r/<summary\b[^>]*>/, html)
    assert summary =~ ~s(id="user-trigger")
    assert summary =~ ~s(aria-label="Open user menu")
    assert summary =~ ~s(class="menu-trigger")
    assert html =~ ~s(class="jidoka-disclosure__body wide-popup")
  end

  test "linked metrics keep their ID and attributes on the destination anchor" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Data.metric id="static-metric" label="Repositories" value={12} />
      <UI.Data.metric id="href-metric" label="Recent changes" value={7} href="#changes" />
      <UI.Data.metric
        id="navigate-metric"
        label="Decisions due"
        value={4}
        navigate="/cases"
        data-kind="decisions"
      />
      <UI.Data.metric id="patch-metric" label="Selected cases" value={1} patch="/review?selected=1" />
      """)

    assert html =~ ~r/<div\b[^>]*id="static-metric"/
    assert [href] = Regex.run(~r/<a\b[^>]*id="href-metric"[^>]*>/, html)
    assert href =~ ~s(href="#changes")
    assert [navigate] = Regex.run(~r/<a\b[^>]*id="navigate-metric"[^>]*>/, html)
    assert navigate =~ ~s(href="/cases")
    assert navigate =~ ~s(data-phx-link="redirect")
    assert navigate =~ ~s(data-kind="decisions")
    assert [patch] = Regex.run(~r/<a\b[^>]*id="patch-metric"[^>]*>/, html)
    assert patch =~ ~s(href="/review?selected=1")
    assert patch =~ ~s(data-phx-link="patch")
    assert html =~ ~s(<span class="jidoka-metric__label">Decisions due</span>)
  end

  test "a page header renders back navigation, title, description, and metadata in order" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Layout.page_header title="Repository evidence" description="Checks for this commit.">
        <:back><UI.Navigation.link href="/cases">Back to cases</UI.Navigation.link></:back>
        <:meta>
          <UI.Badge.badge tone="success">Current</UI.Badge.badge>
        </:meta>
        <:actions><UI.Button.button>Refresh evidence</UI.Button.button></:actions>
      </UI.Layout.page_header>
      """)

    assert html =~
             ~r|<a\b[^>]*href="/cases"[^>]*>\s*Back to cases\s*</a>\s*</div>\s*<h1>Repository evidence</h1>|s

    assert html =~
             ~r|<p>Checks for this commit\.</p>\s*<div class="jidoka-page-header__meta">.*Current.*Refresh evidence|s
  end

  test "the field associates its label, description, and errors with the control" do
    assigns = %{form: to_form(%{"query" => "draft"}, as: :filters)}

    html =
      rendered_to_string(~H"""
      <UI.Field.input
        field={@form[:query]}
        label="Search cases"
        type="search"
        description="Use at least six characters."
        errors={["Search is too short."]}
      />
      """)

    assert html =~ ~s(for="filters_query")
    assert html =~ ~s(name="filters[query]")
    assert html =~ ~s(value="draft")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~s(aria-describedby="filters_query-help filters_query-errors")
    assert html =~ ~s(id="filters_query-errors")
  end

  test "the native controls share field attributes and keep the checkbox fallback separate" do
    for type <- ~w(text textarea select radio checkbox) do
      assigns = %{type: type}

      html =
        rendered_to_string(~H"""
        <UI.Field.input
          id="value"
          name="value"
          type={@type}
          label="Value"
          description="Check this field"
          errors={["Try again"]}
          control_class={["extra", nil]}
          disabled
          required
          form="editor"
          phx-blur="validate"
          data-field="one"
        />
        """)

      [control] = Regex.run(~r/<(?:input|textarea|select)\b[^>]*id="value"[^>]*>/, html)
      base = if type in ["radio", "checkbox"], do: "jidoka-choice", else: "jidoka-input"

      for attr <- [
            ~s(name="value"),
            ~s(class="#{base} extra"),
            "disabled",
            "required",
            ~s(aria-invalid="true"),
            ~s(aria-describedby="value-help value-errors"),
            ~s(form="editor"),
            ~s(phx-blur="validate"),
            ~s(data-field="one")
          ] do
        assert control =~ attr
      end

      if type == "checkbox" do
        [hidden] = Regex.run(~r/<input[^>]*type="hidden"[^>]*>/, html)
        assert hidden =~ ~s(value="false")
        assert hidden =~ ~s(form="editor")
        refute hidden =~ "phx-blur"
      end
    end
  end

  test "the combobox prepares help and error relationships for its interactive input" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Controls.combobox
        id="review-team"
        name="team"
        label="Review team"
        options={[{"Operations", "ops"}]}
        description="This team receives approval requests."
        errors={["Select a team."]}
        aria-describedby="team-policy"
        aria-invalid="false"
      />
      """)

    assert html =~ ~s(for="review-team-input")
    assert html =~ ~s(data-jidoka-label="review-team-label")
    assert html =~ ~s(data-jidoka-describedby="review-team-help review-team-errors team-policy")
    assert html =~ ~s(data-jidoka-invalid="true")
    assert html =~ ~s(id="review-team-help")
    assert html =~ ~s(id="review-team-errors")
    refute html =~ ~s(aria-invalid="false")
  end

  test "field control classes apply to native elements and leave the checkbox fallback intact" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Field.input
        id="review"
        name="review"
        type="select"
        class="field-width"
        control_class="control-width"
      />
      <UI.Field.input id="notes" name="notes" type="textarea" control_class="fixed-height" />
      <UI.Field.input
        id="digest"
        name="digest"
        type="checkbox"
        form="settings"
        control_class="theme-check"
        errors={["Select a value."]}
      />
      <UI.Field.input id="ref" name="ref" type="hidden" control_class="form-ref" />
      """)

    assert html =~ ~s(class="jidoka-field field-width")
    assert html =~ ~r/<select\b[^>]*class="jidoka-input control-width"/
    assert html =~ ~r/<textarea\b[^>]*class="jidoka-input fixed-height"/

    assert html =~
             ~r/<input\b[^>]*type="hidden"[^>]*name="digest"[^>]*value="false"[^>]*form="settings"/

    assert html =~
             ~r/<input\b[^>]*type="checkbox"[^>]*class="jidoka-choice theme-check"[^>]*aria-invalid="true"/

    assert html =~ ~r/<input\b[^>]*type="hidden"[^>]*id="ref"[^>]*class="form-ref"/
  end

  test "the table preserves the host's LiveView stream markup" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Table.table label="Cases">
        <tbody id="case-stream" phx-update="stream">
          <tr id="case-1">
            <td>Review CI</td>
          </tr>
        </tbody>
      </UI.Table.table>
      """)

    assert html =~ ~s(<table class="jidoka-table" aria-label="Cases">)
    assert html =~ ~s(<tbody id="case-stream" phx-update="stream">)
    assert html =~ ~s(<tr id="case-1">)
  end

  test "an attachment can have an action or just file details" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Content.attachments>
        <:item name="build.log" detail="14 KB" />
        <:item name="report.pdf">Download report</:item>
      </UI.Content.attachments>
      """)

    assert html =~ "build.log"
    assert html =~ "14 KB"
    assert html =~ "report.pdf"
    assert html =~ "Download report"
  end

  test "theme scope keeps color mode, palette, and density independent" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Theme.scope mode="system" palette="rosewood" density="compact">
        <UI.Button.button>Review</UI.Button.button>
      </UI.Theme.scope>
      """)

    assert html =~ ~s(data-jidoka-theme="system")
    assert html =~ ~s(data-jidoka-palette="rosewood")
    assert html =~ ~s(data-jidoka-density="compact")
    assert html =~ "jidoka-ui"
  end

  test "plum palette is accepted and defined in the stylesheet" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Theme.scope mode="dark" palette="plum">
        <UI.Button.button>Review</UI.Button.button>
      </UI.Theme.scope>
      """)

    assert html =~ ~s(data-jidoka-palette="plum")

    alias Jidoka.UI.Tokens.{Color, Stylesheet}
    css = Stylesheet.read(Path.expand("../../priv/static/jidoka_ui.css", __DIR__))
    assert css =~ ~s(.jidoka-ui[data-jidoka-palette="plum"])
    {:ok, plum} = Color.eval("hsl(306 38% 50%)", :dark)
    assert css =~ "--jidoka-accent-dark: #{Color.to_hex(plum)};"
  end

  test "table controls expose one sort direction and support a mixed visible selection" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Table.table label="Cases">
        <thead>
          <tr>
            <th scope="col">
              <UI.Table.selection_checkbox id="visible" label="Select visible" mixed phx-click="select" />
            </th>
            <UI.Table.sort_header on_sort="sort" sort_key="title" direction="descending">
              Case
            </UI.Table.sort_header>
            <UI.Table.sort_header>Evidence</UI.Table.sort_header>
          </tr>
        </thead>
      </UI.Table.table>
      """)

    assert length(Regex.scan(~r/aria-sort=/, html)) == 1
    assert html =~ ~s(aria-sort="descending")
    assert html =~ ~s(phx-value-column="title")
    assert html =~ ~s(phx-hook="Indeterminate")
    assert html =~ "data-indeterminate"
    assert html =~ ~r/<label class="jidoka-table-choice-target">\s*<input/
  end

  test "data table keeps stream IDs, row slots, and the host sort event" do
    assigns = %{rows: LiveStream.new(:cases, 0, [%{id: 7, title: "Review"}], [])}

    html =
      rendered_to_string(~H"""
      <UI.Table.data_table
        label="Cases"
        rows={@rows}
        stream_id="case-stream"
        on_sort="sort"
        target={%Phoenix.LiveComponent.CID{cid: 2}}
        row_selected={fn record -> record.id == 7 end}
      >
        <:select_all>
          <UI.Table.selection_checkbox id="select-cases" label="Select this page" mixed />
        </:select_all>
        <:selection :let={{id, record}}>
          <UI.Table.selection_checkbox id={id <> "-select"} label={record.title} checked />
        </:selection>
        <:col :let={{_id, record}} label="Case" row_header sort_key={:title} sort_direction="ascending">
          {record.title}
        </:col>
        <:col label="Status">Open</:col>
        <:action :let={{_id, record}}>
          <button phx-click="inspect" phx-value-id={record.id}>Inspect</button>
        </:action>
      </UI.Table.data_table>
      """)

    assert html =~ ~s(<tbody id="case-stream" phx-update="stream">)
    assert html =~ ~s(<tr id="cases-7" data-selected>)
    assert html =~ ~s(id="cases-7-select")
    assert html =~ "data-indeterminate"
    assert html =~ ~r/<th scope="row">\s*Review\s*<\/th>/
    assert html =~ ~s(aria-sort="ascending")

    assert [sort_button] = Regex.run(~r/<button\b[^>]*phx-click="sort"[^>]*>/, html)
    assert sort_button =~ ~s(phx-target="2")
    assert sort_button =~ ~s(phx-value-column="title")

    assert html =~ ~s(phx-click="inspect" phx-value-id="7")
    refute html =~ "No records."
  end

  test "data table renders a custom empty state for an empty list" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Table.data_table label="Cases" rows={[]}>
        <:col :let={{_id, record}} label="Case">{record.title}</:col>
        <:empty_state>No matching cases</:empty_state>
      </UI.Table.data_table>
      """)

    assert html =~ "No matching cases"
    refute html =~ "No records."
    refute html =~ "phx-update"
  end

  test "a named switch keeps its form checkbox out of the visual control" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Controls.switch id="schedule" name="schedule" label="Run on schedule" checked />
      """)

    assert html =~ ~s(role="switch")
    assert html =~ ~s(aria-checked="true")
    assert [checkbox] = Regex.run(~r/<input\b[^>]*type="checkbox"[^>]*>/, html)
    assert checkbox =~ ~s(name="schedule")
    assert checkbox =~ ~s(aria-hidden="true")
    assert checkbox =~ "jidoka-visually-hidden"
  end

  test "workspace state keeps a live status for loading, empty, and error feedback" do
    for {state, message} <- [
          {"loading", "Loading"},
          {"empty", "No results"},
          {"error", "Could not load results"}
        ] do
      assigns = %{state: state}

      html =
        rendered_to_string(~H"""
        <UI.Feedback.workspace_state id="results" state={@state} />
        """)

      assert [_, status] = Regex.run(~r/role="status" aria-atomic="true">\s*([^<]+)/, html)
      assert String.trim(status) == message
      assert length(Regex.scan(~r/role="status"/, html)) == 1
    end
  end

  test "confirmation declares its focus hook and accessible name and description" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Review.confirmation_dialog
        id="approve"
        title="Approve review"
        description="Check the target."
        on_open_change="dialog"
      >
        <UI.Review.permission_scope target="run-42" permission="Review" effect="Record a decision" />
        <:actions><UI.Button.button data-close>Cancel</UI.Button.button></:actions>
      </UI.Review.confirmation_dialog>
      """)

    assert html =~ ~s(phx-hook="FocusTrap")
    assert html =~ ~s(role="alertdialog")
    assert html =~ ~s(aria-labelledby="approve-title")
    assert html =~ ~s(aria-describedby="approve-desc")
    assert html =~ ~s(data-on-open-change-target="#approve")
    assert html =~ "run-42"
  end

  test "file input associates help and error messages with the real upload ID" do
    socket = Phoenix.LiveView.allow_upload(%Phoenix.LiveView.Socket{}, :fixture, accept: ~w(.txt))

    upload = socket.assigns.uploads.fixture
    assigns = %{upload: upload}

    html =
      rendered_to_string(~H"""
      <UI.Content.file_input
        id="evidence"
        label="Evidence file"
        description="Use a plain text file."
        errors={["This file is too large."]}
        upload={@upload}
        disabled
      />
      """)

    assert html =~ ~s(for="#{upload.ref}")
    assert html =~ ~s(id="#{upload.ref}")
    assert html =~ ~s(aria-describedby="evidence-help evidence-errors")
    assert html =~ ~s(aria-invalid="true")
    assert html =~ ~r/<input\b[^>]*\sdisabled(?:\s|>)/
  end
end
