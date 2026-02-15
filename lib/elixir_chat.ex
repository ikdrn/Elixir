defmodule ElixirChat do
  @moduledoc """
  Elixir Chat Application

  A real-time chat system leveraging Elixir's key features:
  - Concurrency: Handles multiple users simultaneously with GenServer
  - Pattern Matching: Elegant message routing with case/pattern matching
  - Fault Tolerance: OTP supervision trees for self-healing processes
  - Immutability: Functional state management
  - Distributed: Can be scaled to multiple nodes

  This application demonstrates:
  1. GenServer for concurrent state management
  2. Supervisor for process management and fault tolerance
  3. Pattern matching for message handling
  4. ETS for persistent state storage
  5. TCP server for client connections
  """

  @doc """
  Start the chat application
  """
  def start do
    IO.puts("🚀 ElixirChat - Concurrent Chat System")
    IO.puts("Starting application...")
    Application.start(:elixir_chat)
  end

  @doc """
  Get chat room info
  """
  def room_info(room_name \\ :default) do
    ElixirChat.ChatRoom.info(room_name)
  end

  @doc """
  Get all active users
  """
  def list_users do
    ElixirChat.UserManager.list_users()
  end

  @doc """
  Get server status
  """
  def status do
    %{
      users: list_users(),
      rooms: ElixirChat.ChatRoom.list_rooms()
    }
  end
end
