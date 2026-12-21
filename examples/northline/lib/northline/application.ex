defmodule Northline.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Phoenix.PubSub, name: Northline.PubSub},
      Northline.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: Northline.Supervisor)
  end
end
