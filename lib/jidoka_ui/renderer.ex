defmodule Jidoka.UI.Renderer do
  @moduledoc "A behavior for renderers that consume a complete Surface."

  @callback render(Jidoka.UI.Surface.t(), keyword()) :: {:ok, term()} | {:error, term()}
end
