defmodule ChatPersist.ChatCluster do
  @moduledoc """
  Cluster utilities useing :pg for cross-node process group
  """

  @group :chat_room_group

  @doc """
  Join current process (or given pid) to a room group.
  """
  def join(room, pid \\self()) do
    :pg.join(@group, room, pid)
  end

  @doc """
  Leave room group.
  """
  def leave(room, pid \\ self()) do
    :pg.leave(@group, room, pid)
  end

  @doc """
  List members (PIDs) in a room
  """
  def members(room) do
    :pg.get_members(@group, room)
  end

  @doc """
  Broadcast a message to all members in the room (across nodes).
  """
  def say(room, user, text) do
    for pid <- members(room) do
      send(pid, {:chat, room, user, text})
    end
    :ok
  end

end
