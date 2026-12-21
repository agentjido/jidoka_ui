defmodule JidokaUIStorybook.Starters do
  @moduledoc false

  # The public HEEx call is independent of the demo LiveView. Use host
  # assigns for data. The full variation and host remain available separately.
  def component("Inference.selector"),
    do: ~S"""
    <Jidoka.UI.Inference.selector id="picker" form={@form} sources={@sources}
      on_scan="scan" on_change="change" on_submit="submit" />
    """

  def component("Auth.password_form"),
    do: ~S"""
    <Jidoka.UI.Auth.password_form id="sign-in" form={@form} mode={:sign_in}
      phx-submit="sign-in" />
    """

  def component("Field.input"),
    do: ~S|<Jidoka.UI.Field.input field={@form[:title]} label="Title" />|

  def component("Controls.combobox"),
    do: ~S"""
    <Jidoka.UI.Controls.combobox id="model" name="model" label="Model"
      options={@options} />
    """

  def component("Command.palette"),
    do: ~S"""
    <Jidoka.UI.Command.palette id="commands" on_select="run_command">
      <:action value="open" label="Open run" />
    </Jidoka.UI.Command.palette>
    """

  def component("DatePicker.date_picker"),
    do: ~S"""
    <Jidoka.UI.DatePicker.date_picker id="release-date" name="date" label="Release date"
      on_select="pick-date" on_month_change="change-month" />
    """

  def component(_), do: nil

  # Single-control stories already declare their inputs. Replace large
  # fixture values with host assigns and show one item for a required slot.
  def control(row, variation) do
    component(row.name) || call(row, variation)
  end

  defp call(row, variation) do
    attrs =
      for a <- row.attrs,
          key = to_string(a.name),
          a.required or
            (String.starts_with?(key, "on_") and Map.has_key?(variation.attributes, a.name)) do
        value = variation.attributes[a.name]

        if is_binary(value) and String.match?(value, ~r/^[a-zA-Z0-9 _.-]+$/),
          do: ~s(#{key}="#{value}"),
          else: "#{key}={@#{key}}"
      end

    tag = "Jidoka.UI." <> row.name
    open = Enum.join(["<" <> tag | attrs], " ")

    if Enum.any?(row.slots, & &1.required),
      do: open <> ">\n  " <> hd(variation.slots) <> "\n</" <> tag <> ">",
      else: open <> " />"
  end

  def recipe("chat"),
    do: ~S"""
    <Jidoka.UI.Chat.transcript id="history">
      <:history :if={@older}><Jidoka.UI.Button.button phx-click="history">Earlier messages</Jidoka.UI.Button.button></:history>
      <Jidoka.UI.Chat.message :for={m <- @messages} id={m.id} author={m.author} text={m.text} />
    </Jidoka.UI.Chat.transcript>
    <form phx-submit="send">
      <Jidoka.UI.Chat.composer id="draft" field={@form[:text]}>
        <:actions><Jidoka.UI.Button.button type="submit">Send</Jidoka.UI.Button.button></:actions>
      </Jidoka.UI.Chat.composer>
    </form>
    """

  def recipe("inference"),
    do: component("Inference.selector") |> String.replace(~s(on_scan="scan"), "on_scan={nil}")

  def recipe("record"),
    do: ~S"""
    <Jidoka.UI.Collection.record_page id="records" page={@page} on_edit="edit" />
    <Jidoka.UI.RecordEditor.field_form id="record" label="Decision" fields={@fields} on_submit="save" />
    """

  def recipe("review"),
    do: ~S"""
    <Jidoka.UI.Review.permission_scope target={@target} permission={@permission} effect={@effect} />
    <Jidoka.UI.Button.button phx-click="inspect">Inspect</Jidoka.UI.Button.button>
    <Jidoka.UI.Review.evidence_panel id="evidence" title="Evidence">
      {@evidence}
    </Jidoka.UI.Review.evidence_panel>
    """

  def example("appearance_editor"),
    do:
      ~S|<Jidoka.UI.Theme.editor id="appearance" draft={@draft} on_change="preview" on_save="save" />|

  def example("chat_context"),
    do: ~S"""
    <Jidoka.UI.Chat.context_scope scope="Next reply">
      <:source label="Release notes" on_remove="remove-context" />
    </Jidoka.UI.Chat.context_scope>
    """

  def example("flow_builder"),
    do: ~S|<Jidoka.UI.FlowBuilder.board graph={@graph} on_change="edit" />|

  def example("record_workbench"),
    do: ~S"""
    <Jidoka.UI.Collection.record_workbench count={@count}>
      <:filters><Jidoka.UI.Collection.saved_view_picker id="filter" views={@views} on_select="choose-view" /></:filters>
      <label :for={record <- @records}>
      <input type="checkbox" checked={record.selected} phx-click="select-record" phx-value-id={record.id} />
      {record.title}
    </label>
      <:actions><Jidoka.UI.Button.button phx-click="review-selected">Review</Jidoka.UI.Button.button></:actions>
    </Jidoka.UI.Collection.record_workbench>
    """

  def example("source_browser"),
    do: ~S|<Jidoka.UI.Sources.browser id="reports" nodes={@reports} on_select="report" />|

  def example("choice_card"),
    do: ~S"""
    <Jidoka.UI.Chat.choice_card id="choice" message_id={@message_id} title="Which version?"
      options={@options} can_respond={@allowed} on_response="respond-to-card" />
    """

  def example("conversations"),
    do: ~S"""
    <form phx-submit="search">
      <Jidoka.UI.Field.input type="search" name="query" label="Search messages" />
    </form>
    <Jidoka.UI.Chat.thread_link :for={thread <- @results} count={thread.count} href={thread.href} />
    """

  def example("small_room"),
    do: ~S"""
    <form phx-change="validate-post" phx-submit="post">
      <input type="hidden" name="post[room]" value={@room_id} />
      <input type="hidden" name="post[retry]" value={@retry} />
      <Jidoka.UI.Chat.composer id="reply" field={@post[:text]}>
        <:actions>
          <Jidoka.UI.Button.button type="button" phx-click="attach" phx-value-room={@room_id}>Attach</Jidoka.UI.Button.button>
          <Jidoka.UI.Button.button type="submit">Send</Jidoka.UI.Button.button>
        </:actions>
      </Jidoka.UI.Chat.composer>
    </form>
    """

  def example("badge_variants"),
    do: ~S|<Jidoka.UI.Badge.label value="eval" text="Evaluation" on_remove="remove_label" />|

  def example("button_hierarchy"),
    do: ~S"""
    <Jidoka.UI.Button.group label="Release">
      <Jidoka.UI.Button.button>Publish</Jidoka.UI.Button.button>
      <Jidoka.UI.Button.button variant="secondary">Save draft</Jidoka.UI.Button.button>
    </Jidoka.UI.Button.group>
    """

  def example("code_view"),
    do:
      ~S|<Jidoka.UI.Content.code_view id="code" label="Source" code={@code} on_wrap="set_wrap" />|

  def example("combobox_async"),
    do:
      ~S|<Jidoka.UI.Controls.combobox id="tools" name="tools[]" label="Tools" multiple options={@options} loading={@loading} on_change="select_tools" />|

  def example("command_scopes"), do: component("Command.palette")

  def example("data_table_tools"),
    do: ~S"""
    <Jidoka.UI.Table.data_table label="Runs" rows={@runs} row_id={& &1.id}>
      <:col :let={{_, run}} label="Run" row_header>{run.id}</:col>
    </Jidoka.UI.Table.data_table>
    """

  def example("dialog_sheet"), do: dialog("Rename agent")

  def example("file_tree"),
    do:
      ~S|<Jidoka.UI.Files.file_tree id="files" label="Files" nodes={@nodes} on_select="open_file" />|

  def example("form_validation"),
    do: ~S"""
    <Jidoka.UI.Controls.validation_summary id="errors">
      <:error :for={error <- @errors} field_id={error.id}>{error.message}</:error>
    </Jidoka.UI.Controls.validation_summary>
    """

  def example("input_adornments"),
    do:
      ~S|<Jidoka.UI.Field.input field={@form[:summary]} label="Summary" maxlength={100} counter />|

  def example("load_newer"),
    do:
      ~S|<Jidoka.UI.Feedback.load_more id="more" direction="newer" count={@count} on_load="load_signals" />|

  def example("shortcut_help"),
    do: ~S"""
    <Jidoka.UI.Overlay.shortcut_help id="shortcuts">
      <:shortcut keys={["?"]}>Show shortcuts</:shortcut>
    </Jidoka.UI.Overlay.shortcut_help>
    """

  def example("skeleton_shapes"),
    do: ~S|<Jidoka.UI.Feedback.skeleton shape="message" lines={3} />|

  def example("tabs_overflow"),
    do: ~S"""
    <Jidoka.UI.Navigation.tabs id="tabs" value={@tab} on_change="set_tab" lazy>
      <:tab :for={t <- @tabs} value={t.id} label={t.label}>{t.content}</:tab>
    </Jidoka.UI.Navigation.tabs>
    """

  def example("toast_actions"),
    do: ~S"""
    <Jidoka.UI.Feedback.toast_region id="notifications">
      <:toast tone="danger" title="Failed" action="Retry" on_action="retry_run" value={@run_id} duration={0}>Try again.</:toast>
    </Jidoka.UI.Feedback.toast_region>
    """

  def example("closing_section"),
    do: ~S"""
    <Jidoka.UI.Marketing.call_to_action title="Review a release">
      <:actions><Jidoka.UI.Navigation.link href={@url}>Start</Jidoka.UI.Navigation.link></:actions>
    </Jidoka.UI.Marketing.call_to_action>
    """

  def example("contact"),
    do:
      ~S|<Jidoka.UI.Marketing.contact_panel id="contact" form={@form} on_submit="send-contact" />|

  def example("product_hero"),
    do: ~S|<Jidoka.UI.Marketing.hero title={@title} description={@summary} />|

  def example("proof_band"),
    do: ~S"""
    <Jidoka.UI.Marketing.stats title="Release checks">
      <:metric label="Passed" value={@passed} />
    </Jidoka.UI.Marketing.stats>
    """

  def example("action_menus"),
    do: ~S"""
    <Jidoka.UI.Chelekom.Menu.menu id="account">
      <:trigger>Account</:trigger>
      <Jidoka.UI.Chelekom.Menu.menu_item phx-click="menu-action" phx-value-id="settings">Settings</Jidoka.UI.Chelekom.Menu.menu_item>
    </Jidoka.UI.Chelekom.Menu.menu>
    """

  def example("action_overlays"), do: dialog("Edit note")

  def example("action_toolbar"),
    do: ~S"""
    <Jidoka.UI.Layout.toolbar>
      <Jidoka.UI.Button.button phx-click="run-check">Run checks</Jidoka.UI.Button.button>
    </Jidoka.UI.Layout.toolbar>
    """

  def example("sign_in_panel"),
    do:
      String.replace(
        component("Auth.password_form"),
        ~s(phx-submit="sign-in"),
        ~s(phx-submit="preview-sign-in")
      )

  def example("upload_queue"),
    do: ~S"""
    <form phx-change="select" phx-submit="select">
      <Jidoka.UI.Upload.queue id="upload" upload={@uploads.sample_files} on_cancel="cancel" />
    </form>
    """

  defp dialog(title),
    do: """
    <Jidoka.UI.Overlay.dialog id="edit">
      <:trigger>Edit</:trigger>
      <:title>#{title}</:title>
      {@content}
    </Jidoka.UI.Overlay.dialog>
    """
end
