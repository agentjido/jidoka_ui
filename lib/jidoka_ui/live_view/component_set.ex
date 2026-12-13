defmodule Jidoka.UI.LiveView.ComponentSet do
  @moduledoc """
  A LiveView markup implementation for one renderer-independent Catalog.

  A ComponentSet decides which HTML elements implement semantic components.
  A Theme supplies presentation attributes to that markup.
  """

  @type assigns :: %{
          required(:node) => Jidoka.UI.Node.t(),
          required(:children) => [Phoenix.LiveView.Rendered.t()],
          required(:events) => map(),
          required(:surface) => Jidoka.UI.Surface.t(),
          required(:region) => Jidoka.UI.Region.t(),
          required(:theme) => Jidoka.UI.LiveView.Theme.selection(),
          required(:target) => term(),
          required(:dom_id) => String.t()
        }

  @callback catalog() :: Jidoka.UI.SurfaceCatalog.t()
  @callback render(assigns()) :: Phoenix.LiveView.Rendered.t()
end
