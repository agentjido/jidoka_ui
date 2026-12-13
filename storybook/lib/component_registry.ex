defmodule JidokaUIStorybook.ComponentRegistry do
  @moduledoc false

  @reference Path.expand("../../docs/reference", __DIR__)

  # These components deliberately expose a narrower surface. Keep the
  # exception list small and check it against the compiled attributes.
  @limits [
    {~w(Auth.code_form Auth.confirmation_form Auth.password_form Auth.request_form),
     "Global attributes pass to the shared action form. Style the enclosing section for layout."},
    {~w(Table.selection_checkbox),
     "Global attributes apply to the checkbox. The label sets the size of the click target."},
    {~w(Field.password_input Collection.saved_view_picker),
     "The class applies to the group or form. Use named fields to configure the input."},
    {~w(Agent.capability_sheet Agent.config_editor Agent.roster Operations.budget_meter
        Operations.eval_results Operations.health_tree Operations.model_fallback
        Operations.schedule_list Operations.usage_summary Workspace.browser_view
        Workspace.connector_list Workspace.shell_session Workspace.workflow_canvas),
     "The class styles the outer view. Configure actions with the named events and slots."},
    {~w(Overlay.confirm_dialog Overlay.shortcut_help Table.column_menu Table.sort_header),
     "Use class for layout. The component sets the roles and connects its controls."},
    {~w(Field.clear_button Table.row_menu),
     "Use the named control attributes. The component connects the target and keyboard actions."},
    {~w(Collection.record_page RecordEditor.field_form),
     "Use the named fields and events. Put layout attributes on a surrounding container."},
    {~w(Review.diff_viewer Review.revision_summary Review.run_summary Review.tool_call_row),
     "The review owns this markup. Apply layout and tracking attributes to the enclosing panel."}
  ]
  @limits_by_name for {names, note} <- @limits, name <- names, into: %{}, do: {name, note}

  def entries do
    guidance =
      for ["", name, use, avoid, ""] <-
            @reference
            |> Path.join("do-and-dont.md")
            |> File.stream!()
            |> Stream.map(&String.split(String.trim(&1), "|")),
          into: %{} do
        {String.trim(name) |> String.trim("`"), String.trim(use) <> " " <> String.trim(avoid)}
      end

    %{"components" => entries} =
      @reference |> Path.join("component-index.json") |> File.read!() |> Jason.decode!()

    for entry <- entries do
      [family, _] = String.split(entry["name"], ".")

      %{
        name: entry["name"],
        family: family,
        status: entry["status"],
        description:
          entry["purpose"]
          |> String.split("##", parts: 2)
          |> hd()
          |> String.trim()
          |> String.replace(~r/^[A-Z]\d+\.\s+/, ""),
        attributes: entry["attributes"],
        extension_note: @limits_by_name[entry["name"]],
        slots: entry["slots"],
        function: entry["function"],
        guidance: Map.get(guidance, family),
        events: Enum.map_join(entry["events"], ", ", & &1["attribute"]),
        path: "/" <> entry["story"]
      }
    end
  end
end
