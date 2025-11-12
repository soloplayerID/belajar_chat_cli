defmodule ChatPersist.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Start the PG process supervisor
      %{
        id: :pg,
        start: {:pg, :start_link, []}
      },

      # Cache layer
      {ChatPersist.ChatCache, []}
    ]

    opts = [strategy: :one_for_one, name: ChatPersist.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
