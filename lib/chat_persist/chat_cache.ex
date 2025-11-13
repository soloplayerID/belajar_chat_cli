defmodule ChatPersist.ChatCache do
  use GenServer

  @ets_table :chat_cache
  @mnesia_table :messages

  # ------ Public API -------

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def add(room, user, text)do
    GenServer.call(__MODULE__, {:add, room, user, text})
  end

  def list(room) do
    GenServer.call(__MODULE__, {:list, room})
  end

  def clear(room) do
    GenServer.call(__MODULE__, {:clear, room})
  end

  # ------ Callbacks ------

  @impl true
  def init(state) do
    # Create ETS if not exist
    :ets.new(@ets_table, [:named_table, :bag, :public, read_concurrency: true])
    {:ok, state}
  end

  @impl true
  def handle_call({:add, room, user, text}, _from, state) do
    msg = "[#{user}] #{text}"

    # 1 Write to ETS
    :ets.insert(@ets_table, {room, msg})

    # 2 Write to Mnsia sync
    :mnesia.transaction(fn ->
      :mnesia.write({@mnesia_table, room, user, text})
    end)

    {:reply, :ok, state}
  end

  @impl true
  def handle_call({:list, room}, _from, state) do
    case :ets.lookup(@ets_table, room) do
      [] ->
        # Cache miss -> get from Mnesia
        # {:atomic, records} =
        #   :mnesia.transaction(fn ->
        #     :mnesia.match_object({@mnesia_table, room, :_, :_})
        #   end)
        result = :mnesia.transaction(fn ->
          :mnesia.match_object({@mnesia_table, room, :_, :_})
        end)

        records = case result do
          {:atomic, recs} -> recs
          {:aborted, {:no_exists, _}} -> []
          {:aborted, _reason} -> []
        end

          msgs =
            Enum.map(records, fn {_table, ^room, user, text} ->
              "[#{user}] #{text}"
            end)

            # Warn cache (write to ETS)
            Enum.each(msgs, fn msg ->
              :ets.insert(@ets_table, {room, msg})
            end)

            {:reply, msgs, state}

            ets_rows ->
              messages = Enum.map(ets_rows, fn {_room, msg} -> msg end)
              {:reply, messages, state}
    end
  end

  @impl true
  def handle_call({:clear, room}, _from, state) do
    #1. Clear ETS cache for this room
    :ets.match_delete(@ets_table, {room, :_})

    #2. Clear persistent messages in Mnesia
    :mnesia.transaction(fn ->
      records = :mnesia.match_object({@mnesia_table, room, :_, :_})

      Enum.each(records, fn rec ->
        :mnesia.delete_object(rec)
      end)
    end)


    {:reply, :ok, state}
  end

end
