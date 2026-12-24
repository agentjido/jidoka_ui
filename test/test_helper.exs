# Plumbline requires Elixir 1.20. On older versions, the API contracts compile to nothing.
unless Code.ensure_loaded?(Plumbline.APICase) do
  defmodule Plumbline.APICase do
    @moduledoc false
    defmacro __using__(opts) do
      quote do
        use ExUnit.Case, unquote(opts)
        import Plumbline.APICase
      end
    end

    defmacro public_api(_module, _block), do: nil
    defmacro internal(_module), do: nil
  end
end

ExUnit.start()
