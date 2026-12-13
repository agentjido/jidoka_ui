defmodule Jidoka.UI.Examples.Lifecycle.Catalog do
  @moduledoc false

  alias Jidoka.UI.SurfaceCatalog
  alias Jidoka.UI.SurfaceCatalog.{Basic, Capability}

  def catalog do
    basic = Basic.catalog()

    capabilities = %{
      "tea.advance" =>
        Capability.new!(%{
          id: "tea.advance",
          event: "tea.advance",
          risk: :normal
        })
    }

    SurfaceCatalog.new!(basic.id, basic.components, capabilities)
  end
end
