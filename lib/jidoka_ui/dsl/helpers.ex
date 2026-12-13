defmodule Jidoka.UI.DSL.Helpers do
  @moduledoc false

  @doc "Creates a runtime-data binding for Node properties or Intent input."
  def bind(path), do: Jidoka.UI.bind(path)

  @doc "Creates a child Region mount."
  def region(id), do: Jidoka.UI.Child.region(id)
end
