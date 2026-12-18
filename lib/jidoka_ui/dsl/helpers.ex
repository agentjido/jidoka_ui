defmodule Jidoka.UI.DSL.Helpers do
  @moduledoc false

  alias Jidoka.UI.Child

  @doc "Creates a runtime-data binding for Node properties or Intent input."
  def bind(path), do: Jidoka.UI.bind(path)

  @doc "Creates a child Region mount."
  def region(id), do: Child.region(id)
end
