defmodule UISpike.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Phoenix.PubSub, name: UISpike.PubSub},
      UISpike.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: UISpike.Supervisor)
  end
end
