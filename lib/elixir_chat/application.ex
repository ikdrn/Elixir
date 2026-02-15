defmodule ElixirChat.Application do
  @moduledoc """
  Application supervisor that starts the chat system.

  Demonstrates OTP supervision tree design:
  - Main supervisor oversees UserManager and RoomSupervisor
  - UserManager tracks all connected users
  - RoomSupervisor manages dynamic chat room creation
  - TCP server handles client connections
  """

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # UserManager: Tracks and manages all user sessions
      ElixirChat.UserManager,

      # RoomSupervisor: Dynamic supervisor for chat rooms
      {DynamicSupervisor, name: ElixirChat.RoomSupervisor, strategy: :one_for_one},

      # Default room: Always available
      {ElixirChat.ChatRoom, name: :default},

      # TCP Server: Accepts client connections
      {ElixirChat.TCPServer, [port: 4000]}
    ]

    opts = [strategy: :one_for_one, name: ElixirChat.Supervisor]
    result = Supervisor.start_link(children, opts)

    case result do
      {:ok, _pid} ->
        IO.puts("\n✅ ElixirChat Server Started Successfully!")
        IO.puts("📍 Listening on port 4000")
        IO.puts("🔗 Connect with: nc localhost 4000")
        result

      error ->
        error
    end
  end
end
