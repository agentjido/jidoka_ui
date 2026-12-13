defmodule JidokaUIStorybook.Demo.Sample do
  @moduledoc false
  # Keep each standalone preview and its copyable source in one place.
  defmacro sample(name, {:sigil_H, _, [{:<<>>, _, [text]}, _]} = heex) do
    quote do
      def source(unquote(name)), do: unquote(String.trim(text))
      def render(unquote(name), var!(assigns)), do: unquote(heex)
    end
  end
end

defmodule JidokaUIStorybook.Demo.Samples do
  @moduledoc false
  use Phoenix.Component
  import JidokaUIStorybook.Demo.Sample

  sample("Activity.log_viewer", ~H"""
  <Jidoka.UI.Activity.log_viewer
    id="logs"
    following={true}
    on_follow_change="follow"
    rows={[%{id: 1, at: ~U[2026-12-12 10:42:00Z], text: "All checks passed"}]}
  />
  """)

  sample("Activity.timeline_break", ~H"""
  <Jidoka.UI.Activity.timeline_break label="Yesterday" />
  """)

  sample("Badge.counter", ~H"""
  <Jidoka.UI.Badge.counter count={4} label="Waiting for review" tone="info" />
  """)

  sample("Badge.label", ~H"""
  <Jidoka.UI.Badge.label value="release" text="Release" on_remove="remove_label" />
  """)

  sample("Button.icon_button", ~H"""
  <Jidoka.UI.Button.icon_button id="edit-title" icon="edit" label="Edit title" phx-click="edit" />
  """)

  sample("Button.split", ~H"""
  <Jidoka.UI.Button.split id="deploy" label="Deploy" on_click="deploy" on_select="choose">
    <:item value="staging">Deploy to staging</:item>
    <:item value="schedule">Schedule deployment</:item>
  </Jidoka.UI.Button.split>
  """)

  sample("Chat.context_scope", ~H"""
  <Jidoka.UI.Chat.context_scope scope="Release handoff">
    <:source label="Release checklist" on_remove="remove_context" />
  </Jidoka.UI.Chat.context_scope>
  """)

  sample("Chat.recovery", ~H"""
  <Jidoka.UI.Chat.recovery description="Retry with the original sources.">
    <:actions>
      <Jidoka.UI.Button.button phx-click="retry">Retry response</Jidoka.UI.Button.button>
    </:actions>
  </Jidoka.UI.Chat.recovery>
  """)

  sample("Collection.record_workbench", ~H"""
  <Jidoka.UI.Collection.record_workbench label="Release records" count={1}>
    <:filters>Open records</:filters>
    <p>Review release notes</p>
    <:actions>
      <Jidoka.UI.Button.button phx-click="review">Review selected</Jidoka.UI.Button.button>
    </:actions>
  </Jidoka.UI.Collection.record_workbench>
  """)

  sample("Collection.saved_view_picker", ~H"""
  <Jidoka.UI.Collection.saved_view_picker
    id="views"
    value="open"
    on_select="choose"
    views={[{"All records", "all"}, {"Open records", "open"}]}
  />
  """)

  sample("Evidence.freshness", ~H"""
  <Jidoka.UI.Evidence.freshness state="verified" />
  """)

  sample("Field.clear_button", ~H"""
  <Jidoka.UI.Field.input_group>
    <Jidoka.UI.Field.input id="find" name="search" label="Search" value="Release notes" />
    <:suffix><Jidoka.UI.Field.clear_button id="clear" input="find" label="Clear search" /></:suffix>
  </Jidoka.UI.Field.input_group>
  """)

  sample("Field.input_group", ~H"""
  <Jidoka.UI.Field.input_group>
    <:prefix>https://</:prefix>
    <Jidoka.UI.Field.input id="host" name="host" label="Host" value="example.com" />
  </Jidoka.UI.Field.input_group>
  """)

  sample("Layout.container", ~H"""
  <Jidoka.UI.Layout.container>
    <Jidoka.UI.Layout.panel title="Release notes">
      Review changes before publishing.
    </Jidoka.UI.Layout.panel>
  </Jidoka.UI.Layout.container>
  """)

  sample("Marketing.contact_panel", ~H"""
  <Jidoka.UI.Marketing.contact_panel
    id="contact"
    form={to_form(%{}, as: :contact)}
    on_submit="contact"
  />
  """)

  sample("Marketing.signup_form", ~H"""
  <Jidoka.UI.Marketing.signup_form
    id="signup"
    for={to_form(%{}, as: :signup)}
    on_submit="subscribe"
  />
  """)

  sample("Overlay.confirm_dialog", ~H"""
  <Jidoka.UI.Overlay.confirm_dialog
    id="remove"
    target="Draft"
    action="Remove draft"
    effect="The draft will be removed."
    on_confirm="remove"
  >
    <:trigger>Remove draft</:trigger>
  </Jidoka.UI.Overlay.confirm_dialog>
  """)

  sample("Overlay.dialog", ~H"""
  <Jidoka.UI.Overlay.dialog id="review" size="small">
    <:trigger>Review notes</:trigger>
    <:title>Review notes</:title>
    <p>The release is ready.</p>
  </Jidoka.UI.Overlay.dialog>
  """)

  sample("Review.artifact_inspector", ~H"""
  <Jidoka.UI.Review.artifact_inspector id="report" />
  """)

  sample("Review.diff_viewer", ~H"""
  <Jidoka.UI.Review.diff_viewer id="diff" label="Release notes" text="-Draft\n+Ready for review" />
  """)

  sample("Review.revision_summary", ~H"""
  <Jidoka.UI.Review.revision_summary id="revision" revision={3} description="Update release notes" />
  """)

  sample("Review.run_summary", ~H"""
  <Jidoka.UI.Review.run_summary
    id="run"
    run_id="release-42"
    title="Publish checklist"
    state="complete"
  />
  """)

  sample("Review.tool_call_row", ~H"""
  <Jidoka.UI.Review.tool_call_row
    id="verify"
    tool="verify_checklist"
    state="complete"
    at={~U[2026-12-12 10:42:00Z]}
    duration="84 ms"
  />
  """)

  sample("Table.column_menu", ~H"""
  <Jidoka.UI.Table.column_menu
    id="columns"
    columns={[{"Agent", "agent"}, {"State", "state"}]}
    hidden={[]}
    on_change="set_columns"
  />
  """)

  sample("Table.data_table", ~H"""
  <Jidoka.UI.Table.data_table label="Runs" rows={[%{id: "Release agent", state: "Ready"}]}>
    <:col :let={{_, row}} label="Agent" row_header>{row.id}</:col>
    <:col :let={{_, row}} label="State">{row.state}</:col>
  </Jidoka.UI.Table.data_table>
  """)

  sample("Table.row_menu", ~H"""
  <Jidoka.UI.Table.row_menu id="run-menu" label="Run actions" row_id="42" on_select="run_action">
    <:item value="open">Open trace</:item>
    <:item value="retry">Retry</:item>
  </Jidoka.UI.Table.row_menu>
  """)

  def source(_), do: nil
end
