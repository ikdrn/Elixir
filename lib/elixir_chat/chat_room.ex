defmodule ElixirChat.ChatRoom do
  @moduledoc """
  ChatRoom GenServer

  Manages a single chat room with multiple users.
  Demonstrates:
  - GenServer for concurrent state management
  - Pattern matching for message handling
  - Immutable state updates
  - Broadcasting to multiple clients
  """

  use GenServer
  require Logger

  # ============================================================================
  # API
  # ============================================================================

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: opts[:name] || :default_room)
  end

  @doc "Add a user to the chat room"
  def add_user(room, user_name, user_pid) do
    GenServer.call(room, {:add_user, user_name, user_pid})
  end

  @doc "Remove a user from the chat room"
  def remove_user(room, user_name) do
    GenServer.cast(room, {:remove_user, user_name})
  end

  @doc "Broadcast a message to all users in the room"
  def broadcast(room, from_user, message) do
    GenServer.cast(room, {:broadcast, from_user, message})
  end

  @doc "Get information about the chat room"
  def info(room) do
    GenServer.call(room, :info)
  catch
    :exit, _ -> {:error, "Room not found"}
  end

  @doc "List all active rooms"
  def list_rooms do
    # Get default room
    default_room = if Process.whereis(:default), do: [:default], else: []

    # Get dynamic rooms from supervisor
    dynamic_rooms =
      try do
        Supervisor.which_children(ElixirChat.RoomSupervisor)
        |> Enum.map(fn {name, _pid, _type, _modules} -> name end)
      rescue
        _ -> []
      end

    (default_room ++ dynamic_rooms) |> Enum.uniq()
  end

  # ============================================================================
  # GenServer Callbacks
  # ============================================================================

  @impl true
  def init(opts) do
    room_name = opts[:name] || :default_room
    Logger.info("ChatRoom started: #{inspect(room_name)}")

    state = %{
      name: room_name,
      users: %{},
      message_history: [],
      created_at: DateTime.utc_now(),
      max_history: 100
    }

    {:ok, state}
  end

  @impl true
  def handle_call({:add_user, user_name, user_pid}, _from, state) do
    # Pattern match to check if user already exists
    case state.users do
      %{^user_name => _} ->
        Logger.warn("User #{user_name} already in room #{state.name}")
        {:reply, {:error, "User already in room"}, state}

      _ ->
        new_users = Map.put(state.users, user_name, user_pid)
        new_state = %{state | users: new_users}
        Logger.info("User #{user_name} joined room #{state.name}")
        message = "#{user_name} joined the chat"
        broadcast_internal(new_state, "System", message)
        {:reply, :ok, new_state}
    end
  end

  @impl true
  def handle_call(:info, _from, state) do
    info = %{
      room: state.name,
      user_count: map_size(state.users),
      users: Map.keys(state.users),
      created_at: state.created_at,
      message_count: length(state.message_history)
    }

    {:reply, info, state}
  end

  @impl true
  def handle_cast({:remove_user, user_name}, state) do
    # Use pattern matching to remove user
    new_users = Map.delete(state.users, user_name)
    new_state = %{state | users: new_users}
    Logger.info("User #{user_name} left room #{state.name}")
    message = "#{user_name} left the chat"
    broadcast_internal(new_state, "System", message)
    {:noreply, new_state}
  end

  @impl true
  def handle_cast({:broadcast, from_user, message}, state) do
    formatted_message = "#{from_user}: #{message}"
    new_history = [formatted_message | state.message_history] |> Enum.take(state.max_history)
    new_state = %{state | message_history: new_history}

    # Broadcast to all connected users using pattern matching
    Enum.each(state.users, fn {_user_name, user_pid} ->
      send(user_pid, {:message, from_user, message})
    end)

    Logger.debug("Message broadcast in room #{state.name}: #{formatted_message}")
    {:noreply, new_state}
  end

  # ============================================================================
  # Private Functions
  # ============================================================================

  defp broadcast_internal(_state, from_user, message) do
    GenServer.cast(self(), {:broadcast, from_user, message})
  end
end
