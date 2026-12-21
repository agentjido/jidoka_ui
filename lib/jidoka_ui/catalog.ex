defmodule Jidoka.UI.Catalog do
  @moduledoc """
  Component status labels and owners (T3).

  Each public component module has a default status. New components can have a more restrictive status during review.

  - `alpha`: the API can change in any release. Do not use it in a host yet.
  - `beta`: the API is complete and tested. It can change in a minor release,
    with a migration log entry.
  - `stable`: changes follow semantic versioning.
  - `deprecated`: a successor exists. The migration log names it.

  The owner answers questions and approves API changes. Mike names the owner
  of each module. Until then, the owner is "Jidoka UI maintainers".
  """

  @default_owner "Jidoka UI maintainers"

  @stable [
    Jidoka.UI.Activity,
    Jidoka.UI.Auth,
    Jidoka.UI.Badge,
    Jidoka.UI.Billing,
    Jidoka.UI.Button,
    Jidoka.UI.Chart,
    Jidoka.UI.Chat,
    Jidoka.UI.Collection,
    Jidoka.UI.Command,
    Jidoka.UI.Content,
    Jidoka.UI.Controls,
    Jidoka.UI.Data,
    Jidoka.UI.DatePicker,
    Jidoka.UI.Directory,
    Jidoka.UI.Discussion,
    Jidoka.UI.Feedback,
    Jidoka.UI.Field,
    Jidoka.UI.Inference,
    Jidoka.UI.Layout,
    Jidoka.UI.Marketing,
    Jidoka.UI.Navigation,
    Jidoka.UI.RecordDetail,
    Jidoka.UI.RecordEditor,
    Jidoka.UI.Review,
    Jidoka.UI.Sources,
    Jidoka.UI.Table,
    Jidoka.UI.Theme,
    Jidoka.UI.Upload
  ]

  @beta [
    Jidoka.UI.Agent,
    Jidoka.UI.Evidence,
    Jidoka.UI.Files,
    Jidoka.UI.FlowBuilder,
    Jidoka.UI.Icon,
    Jidoka.UI.Operations,
    Jidoka.UI.Overlay,
    Jidoka.UI.Oversight,
    Jidoka.UI.Run,
    Jidoka.UI.Workspace
  ]

  # `{deprecated_module, successor_module}` tuples.
  @successors []

  @doc "Returns `{status, owner}` for a component module."
  @spec status(module()) :: {String.t(), String.t()}
  def status(module) do
    cond do
      List.keymember?(@successors, module, 0) -> {"deprecated", @default_owner}
      module in @beta -> {"beta", @default_owner}
      module in @stable -> {"stable", @default_owner}
      true -> {"alpha", @default_owner}
    end
  end

  @doc "Returns the component status, including new functions under review."
  @spec status(module(), atom()) :: {String.t(), String.t()}
  def status(Jidoka.UI.Chat, :choice_card), do: {"alpha", @default_owner}
  def status(Jidoka.UI.Theme, :editor), do: {"alpha", @default_owner}
  def status(Jidoka.UI.Collection, :record_page), do: {"beta", @default_owner}
  def status(Jidoka.UI.RecordEditor, :field_form), do: {"beta", @default_owner}
  def status(module, _function), do: status(module)

  @doc "Returns the successor of a deprecated module, or nil."
  @spec successor(module()) :: module() | nil
  def successor(module) do
    case List.keyfind(@successors, module, 0) do
      {_, successor} -> successor
      nil -> nil
    end
  end

  @doc "Lists the public component families used by the design system."
  @spec modules() :: [module()]
  def modules do
    {:ok, modules} = :application.get_key(:jidoka_ui, :modules)

    modules
    |> Enum.filter(&public_component_module?/1)
    |> Enum.sort()
  end

  # The renderer composes a whole surface. Its component set supplies the
  # individual controls, which already have their own catalog entries.
  defp public_component_module?(Jidoka.UI.LiveView), do: false

  defp public_component_module?(module) do
    name = inspect(module)

    String.starts_with?(name, "Jidoka.UI.") and
      not String.starts_with?(name, "Jidoka.UI.Chelekom") and
      not String.starts_with?(name, "Jidoka.UI.Tokens") and
      Code.ensure_loaded?(module) and function_exported?(module, :__components__, 0) and
      module.__components__() != %{}
  end
end
