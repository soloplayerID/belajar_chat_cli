defmodule ChatPersist.ChatCluster do
  @moduledoc """
  Cluster utilities using :pg for cross-node process group
  """

  # Gunakan :pg default scope (tidak perlu custom group)
  @pg_scope :pg

  @doc """
  Join current process (or given pid) to a room group.
  """
  def join(room, pid \\ self()) do
    :pg.join(@pg_scope, room, pid)
  end

  @doc """
  Leave room group.
  """
  def leave(room, pid \\ self()) do
    :pg.leave(@pg_scope, room, pid)
  end

  @doc """
  List members (PIDs) in a room
  """
  def members(room) do
    :pg.get_members(@pg_scope, room)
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
