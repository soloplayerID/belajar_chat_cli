defmodule ChatPersist.Application do
  use Application

  @impl true
  def start(_type, _args) do
    # Manually start :pg BEFORE supervision tree
    # This ensures :pg is running before any children try to use it
    case :pg.start_link() do
      {:ok, _pid} -> :ok
      {:error, {:already_started, _pid}} -> :ok
    end

    children = [
      # Cache layer
      {ChatPersist.ChatCache, []}
    ]

    opts = [strategy: :one_for_one, name: ChatPersist.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
