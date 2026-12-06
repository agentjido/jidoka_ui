defmodule Jidoka.UI.Catalog do
  @moduledoc """
  Component status labels and owners (T3).

  Each public component module has one status:

  - `alpha`: the API can change in any release. Do not use it in a host yet.
  - `beta`: the API is complete and tested. It can change in a minor release,
    with a migration log entry.
  - `stable`: changes follow semantic versioning.
  - `deprecated`: a successor exists. The migration log names it.

  The owner answers questions and approves API changes. Mike names the owner
  of each module. Until then, the owner is "Jidoka UI maintainers".
  """

  @default_owner "Jidoka UI maintainers"

  @beta [
    Jidoka.UI.Agent,
    Jidoka.UI.Evidence,
    Jidoka.UI.Files,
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
  def status(module) do
    cond do
      List.keymember?(@successors, module, 0) -> {"deprecated", @default_owner}
      module in @beta -> {"beta", @default_owner}
      true -> {"stable", @default_owner}
    end
  end

  @doc "Returns the successor of a deprecated module, or nil."
  def successor(module) do
    case List.keyfind(@successors, module, 0) do
      {_, successor} -> successor
      nil -> nil
    end
  end

  @doc "Lists the public component modules: `Jidoka.UI.*` modules that define components."
  def modules do
    {:ok, modules} = :application.get_key(:jidoka_ui, :modules)

    modules
    |> Enum.filter(&public_component_module?/1)
    |> Enum.sort()
  end

  defp public_component_module?(module) do
    name = inspect(module)

    String.starts_with?(name, "Jidoka.UI.") and
      not String.starts_with?(name, "Jidoka.UI.Chelekom") and
      not String.starts_with?(name, "Jidoka.UI.Tokens") and
      Code.ensure_loaded?(module) and function_exported?(module, :__components__, 0) and
      module.__components__() != %{}
  end
end
