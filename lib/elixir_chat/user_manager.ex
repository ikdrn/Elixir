defmodule ElixirChat.UserManager do
  @moduledoc """
  UserManager GenServer

  Manages user sessions and connections.
  Demonstrates:
  - Fault tolerance with process monitoring
  - Pattern matching for user state changes
  - ETS-based persistent storage
  - Link-based supervision
  """

  use GenServer
  require Logger

  # ============================================================================
  # API
  # ============================================================================

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  @doc "Register a new user session"
  def register_user(user_name, user_pid) do
    GenServer.call(__MODULE__, {:register, user_name, user_pid})
  end

  @doc "Unregister a user session"
  def unregister_user(user_name) do
    GenServer.cast(__MODULE__, {:unregister, user_name})
  end

  @doc "List all active users"
  def list_users do
    GenServer.call(__MODULE__, :list_users)
  end

  @doc "Get user info"
  def user_info(user_name) do
    GenServer.call(__MODULE__, {:info, user_name})
  catch
    :exit, _ -> {:error, "Service unavailable"}
  end

  # ============================================================================
  # GenServer Callbacks
  # ============================================================================

  @impl true
  def init(_args) do
    # Create ETS table for storing user sessions
    table_name = :user_sessions
    :ets.new(table_name, [:set, :public, :named_table])

    state = %{
      users: %{},
      table: table_name,
      session_count: 0
    }

    Logger.info("UserManager started")
    {:ok, state}
  end

  @impl true
  def handle_call({:register, user_name, user_pid}, _from, state) do
    # Pattern match to check existing user
    case state.users do
      %{^user_name => old_pid} ->
        # If user already exists, disconnect old session
        Logger.warn("User #{user_name} already registered, disconnecting old session")
        send(old_pid, :disconnect)
        register_user_internal(user_name, user_pid, state)

      _ ->
        register_user_internal(user_name, user_pid, state)
    end
  end

  @impl true
  def handle_call(:list_users, _from, state) do
    users_list =
      state.users
      |> Enum.map(fn {name, _pid} -> name end)
      |> Enum.sort()

    {:reply, users_list, state}
  end

  @impl true
  def handle_call({:info, user_name}, _from, state) do
    case state.users do
      %{^user_name => _pid} ->
        info = %{
          name: user_name,
          connected_at: DateTime.utc_now()
        }
        {:reply, info, state}

      _ ->
        {:reply, {:error, "User not found"}, state}
    end
  end

  @impl true
  def handle_cast({:unregister, user_name}, state) do
    new_users = Map.delete(state.users, user_name)
    new_state = %{state | users: new_users, session_count: state.session_count - 1}
    :ets.delete(:user_sessions, user_name)
    Logger.info("User #{user_name} unregistered")
    {:noreply, new_state}
  end

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    # Handle process death and clean up user session
    user_name = find_user_by_pid(state.users, pid)

    case user_name do
      nil ->
        {:noreply, state}

      name ->
        Logger.warn("User process died: #{name}")
        new_users = Map.delete(state.users, name)
        new_state = %{state | users: new_users}
        :ets.delete(:user_sessions, name)
        {:noreply, new_state}
    end
  end

  # ============================================================================
  # Private Functions
  # ============================================================================

  defp register_user_internal(user_name, user_pid, state) do
    # Monitor the user process for fault tolerance
    Process.monitor(user_pid)

    new_users = Map.put(state.users, user_name, user_pid)
    new_state = %{state | users: new_users, session_count: state.session_count + 1}

    # Store in ETS table
    :ets.insert(:user_sessions, {user_name, user_pid, DateTime.utc_now()})

    Logger.info("User #{user_name} registered (Total users: #{new_state.session_count})")
    {:reply, :ok, new_state}
  end

  defp find_user_by_pid(users, pid) do
    # Pattern match to find user by PID
    Enum.find_value(users, fn {name, user_pid} ->
      if user_pid == pid, do: name
    end)
  end
end
