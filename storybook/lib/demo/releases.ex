defmodule JidokaUIStorybook.Demo.Releases do
  @moduledoc false
  use Ash.Domain

  resources do
    resource JidokaUIStorybook.Demo.ReleaseTask
  end
end
