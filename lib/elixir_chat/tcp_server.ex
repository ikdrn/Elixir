defmodule ElixirChat.TCPServer do
  @moduledoc """
  TCP Server for chat connections.

  Demonstrates:
  - Concurrent socket handling
  - Pattern matching for protocol parsing
  - Spawning supervised processes
  - Real-time message forwarding
  """

  use GenServer
  require Logger

  # ============================================================================
  # API
  # ============================================================================

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  # ============================================================================
  # GenServer Callbacks
  # ============================================================================

  @impl true
  def init(opts) do
    port = opts[:port] || 4000
    Logger.info("TCP Server starting on port #{port}")

    {:ok, listen_socket} = :gen_tcp.listen(port, [
      :binary,
      {:packet, :line},
      {:reuseaddr, true},
      {:active, true}
    ])

    # Spawn acceptor loop
    spawn_link(fn -> accept_connections(listen_socket) end)

    {:ok, %{listen_socket: listen_socket, port: port}}
  end

  # ============================================================================
  # Connection Handling
  # ============================================================================

  defp accept_connections(listen_socket) do
    case :gen_tcp.accept(listen_socket) do
      {:ok, socket} ->
        # Spawn a new process for each client connection
        spawn_link(fn -> handle_client(socket, nil) end)
        accept_connections(listen_socket)

      error ->
        Logger.error("Accept error: #{inspect(error)}")
        accept_connections(listen_socket)
    end
  end

  defp handle_client(socket, user_name) do
    receive do
      # Pattern match incoming messages
      {:tcp, ^socket, data} ->
        line = String.trim(data)

        case parse_command(line, user_name) do
          {:login, new_user_name} ->
            # User login
            case ElixirChat.UserManager.register_user(new_user_name, self()) do
              :ok ->
                :gen_tcp.send(socket, "✅ Welcome #{new_user_name}!\n")
                :gen_tcp.send(socket, "Commands: /msg <message>, /users, /rooms, /quit\n")

                # Add user to default room
                case ElixirChat.ChatRoom.add_user(:default, new_user_name, self()) do
                  :ok ->
                    :gen_tcp.send(socket, "📍 Joined room: default\n")
                    handle_client(socket, new_user_name)

                  {:error, reason} ->
                    :gen_tcp.send(socket, "❌ Error: #{reason}\n")
                    handle_client(socket, new_user_name)
                end

              {:error, reason} ->
                :gen_tcp.send(socket, "❌ Error: #{reason}\n")
                handle_client(socket, user_name)
            end

          {:message, message} ->
            if user_name do
              ElixirChat.ChatRoom.broadcast(:default, user_name, message)
              handle_client(socket, user_name)
            else
              :gen_tcp.send(socket, "❌ Please login first with: /login <name>\n")
              handle_client(socket, user_name)
            end

          {:list_users} ->
            users = ElixirChat.UserManager.list_users()
            user_list = Enum.join(users, ", ")
            :gen_tcp.send(socket, "👥 Active users: #{user_list}\n")
            handle_client(socket, user_name)

          {:list_rooms} ->
            rooms = ElixirChat.ChatRoom.list_rooms()
            room_list = Enum.join(rooms, ", ")
            :gen_tcp.send(socket, "🏠 Available rooms: #{room_list}\n")
            handle_client(socket, user_name)

          {:quit} ->
            if user_name do
              ElixirChat.UserManager.unregister_user(user_name)
              ElixirChat.ChatRoom.remove_user(:default, user_name)
            end

            :gen_tcp.send(socket, "👋 Goodbye!\n")
            :gen_tcp.close(socket)

          {:help} ->
            send_help(socket)
            handle_client(socket, user_name)

          {:unknown, cmd} ->
            :gen_tcp.send(socket, "❌ Unknown command: #{cmd}\n")
            send_help(socket)
            handle_client(socket, user_name)
        end

      # Chat message from broadcast
      {:message, from_user, message} ->
        :gen_tcp.send(socket, "💬 #{from_user}: #{message}\n")
        handle_client(socket, user_name)

      # Disconnect signal
      :disconnect ->
        :gen_tcp.close(socket)

      {:tcp_closed, ^socket} ->
        if user_name do
          ElixirChat.UserManager.unregister_user(user_name)
          ElixirChat.ChatRoom.remove_user(:default, user_name)
          Logger.info("User #{user_name} disconnected")
        end

      {:tcp_error, ^socket, reason} ->
        Logger.error("TCP error: #{inspect(reason)}")
        if user_name do
          ElixirChat.UserManager.unregister_user(user_name)
        end
    end
  end

  # ============================================================================
  # Command Parsing
  # ============================================================================

  defp parse_command(line, user_name) do
    case String.split(line, " ", parts: 2) do
      ["/login", name] ->
        {:login, String.trim(name)}

      ["/msg"] ->
        {:unknown, "/msg requires a message"}

      ["/msg", message] ->
        {:message, message}

      ["/users"] ->
        {:list_users}

      ["/rooms"] ->
        {:list_rooms}

      ["/quit"] ->
        {:quit}

      ["/help"] ->
        {:help}

      [""] ->
        {:unknown, "empty message"}

      [message] when user_name ->
        {:message, message}

      [_msg] ->
        {:unknown, "not logged in"}

      _ ->
        {:unknown, line}
    end
  end

  defp send_help(socket) do
    help_text = """
    📖 Available Commands:
      /login <name>        - Login to chat
      /msg <message>       - Send message (or just type message)
      /users              - List active users
      /rooms              - List available rooms
      /quit               - Disconnect
      /help               - Show this help
    """

    :gen_tcp.send(socket, help_text)
  end
end
