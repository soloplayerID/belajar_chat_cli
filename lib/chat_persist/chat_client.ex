defmodule ChatPersist.ChatClient do
  use GenServer

  @doc """
  Start a local chat client process with a username.
  """
  def start_link(username) when is_binary(username) do
    GenServer.start_link(__MODULE__, %{user: username})
  end

  @doc """
  Join a room (subscribe to messages).
  """
  def join(pid, room) do
    GenServer.call(pid, {:join, room})
  end

  @doc """
  Leave a room.
  """
  def leave(pid, room) do
    GenServer.call(pid, {:leave, room})
  end

  # ----- GenServer -----
  @impl true
  def init(state) do
    {:ok, state}
  end

  @impl true
  def handle_call({:join, room}, _from, state) do
    ChatPersist.ChatCluster.join(room, self())
    IO.puts("[joined] #{state.user} -> ##{room}")
    {:reply, :ok, state}
  end

  @impl true
  def handle_call({:leave, room}, _from, state) do
    ChatPersist.ChatCluster.leave(room, self())
    IO.puts("[left] #{state.user} <- ##{room}")
    {:reply, :ok, state}
  end

  # pesan broadcast akan diterima di sini
  @impl true
  def handle_info({:chat, room, user, text}, state) do
    IO.puts("[##{room}] #{user}: #{text}")
    {:noreply, state}
  end


end
