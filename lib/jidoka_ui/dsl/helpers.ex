defmodule Jidoka.UI.DSL.Helpers do
  @moduledoc false

  alias Jidoka.UI.Child

  @doc "Creates a runtime-data binding for Node properties or Intent input."
  @spec bind(String.t()) :: map()
  def bind(path), do: Jidoka.UI.bind(path)

  @doc "Creates a child Region mount."
  @spec region(String.t()) :: Child.t()
  def region(id), do: Child.region(id)
end
