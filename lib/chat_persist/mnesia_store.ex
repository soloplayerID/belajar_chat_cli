defmodule ChatPersist.MnesiaStore do
  @table :messages

  # Write message ina transaction
  def add(room, user, text) do
    :mnesia.transaction(fn ->
      :mnesia.write({@table, room, user, text})
    end)
  end

  # Read messages for a room
  def list(room) do
    {:atomic, records} =
      :mnesia.transaction(fn ->
        :mnesia.match_object({@table, room, :_, :_})
      end)

    records
    |> Enum.map(fn {_table, _room, user, text} ->
      "[#{user}] #{text}"
    end)
  end

  # Delete messages for a room
  def clear(room) do
    :mnesia.transaction(fn ->
      records = :mnesia.match_object({@table, room, :_, :_})

      Enum.each(records, fn rec ->
        :mnesia.delete_object(rec)
      end)
    end)
  end



end
