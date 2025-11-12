defmodule ChatPersist.MessageStore do
  use GenServer

  @table :chat_messages

  ## ------------- public API ------------

  # Dipanggil oleh supervisor (lihat Application.ex)
  def start_link(_args) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  # Simpan pesan: key = room, value = "[user] text"
  def add_message(room, user, text) do
    :ets.insert(@table, {room, "[#{user}] #{text}"})
  end

  # Ambil semua pesan di room (list string)
  def get_messages(room) do
    :ets.lookup(@table, room)
    |> Enum.map(fn {_, msg} -> msg end)
  end

  # hapus semua pesan di room
  def clear(room) do
    :ets.match_delete(@table, {room, :_})
  end

  ## ----------- callback ------------

  @impl true
  def init(:ok) do
    # membuat table ETS saat genServer start
    :ets.new(@table, [:bag, :public, :named_table])
    IO.puts("[ETS] Table #{@table} created.")
    {:ok, %{}}
  end

  # --------- Internal helpers ---------

end
