defmodule JidokaUIStorybook.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    JidokaUIStorybook.Demo.ReleaseTask.seed!()

    children = [
      {Phoenix.PubSub, name: JidokaUIStorybook.PubSub},
      JidokaUIStorybook.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one)
  end
end
