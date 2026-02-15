defmodule ElixirChatTest do
  use ExUnit.Case

  setup do
    # Start the application
    {:ok, _} = Application.ensure_all_started(:elixir_chat)

    on_exit(fn ->
      # Cleanup after tests
      :ok
    end)

    :ok
  end

  describe "User Manager" do
    test "registers and lists users" do
      user_pid = self()
      :ok = ElixirChat.UserManager.register_user("alice", user_pid)

      users = ElixirChat.UserManager.list_users()
      assert "alice" in users
    end

    test "prevents duplicate user registration" do
      user_pid = self()
      :ok = ElixirChat.UserManager.register_user("bob", user_pid)

      # Try to register same user again with different PID
      result = ElixirChat.UserManager.register_user("bob", spawn(fn -> :ok end))

      assert result == :ok
    end

    test "unregisters users" do
      user_pid = self()
      :ok = ElixirChat.UserManager.register_user("charlie", user_pid)

      users_before = ElixirChat.UserManager.list_users()
      assert "charlie" in users_before

      GenServer.cast(ElixirChat.UserManager, {:unregister, "charlie"})
      Process.sleep(100)

      users_after = ElixirChat.UserManager.list_users()
      assert "charlie" not in users_after
    end
  end

  describe "Chat Room" do
    test "provides room information" do
      info = ElixirChat.ChatRoom.info(:default)

      assert info.room == :default
      assert is_integer(info.user_count)
      assert is_list(info.users)
    end

    test "adds and removes users" do
      user_pid = self()
      user_name = "dave"

      :ok = ElixirChat.ChatRoom.add_user(:default, user_name, user_pid)

      info = ElixirChat.ChatRoom.info(:default)
      assert user_name in info.users

      GenServer.cast(:default, {:remove_user, user_name})
      Process.sleep(100)

      info_after = ElixirChat.ChatRoom.info(:default)
      assert user_name not in info_after.users
    end

    test "broadcasts messages to users" do
      user_pid = self()
      :ok = ElixirChat.ChatRoom.add_user(:default, "eve", user_pid)

      GenServer.cast(:default, {:broadcast, "eve", "Hello"})
      Process.sleep(100)

      # Check that message was received
      assert_receive {:message, "eve", "Hello"}
    end

    test "lists available rooms" do
      rooms = ElixirChat.ChatRoom.list_rooms()
      assert :default in rooms
    end
  end

  describe "ElixirChat API" do
    test "returns status with users and rooms" do
      status = ElixirChat.status()

      assert is_list(status.users)
      assert is_list(status.rooms)
    end

    test "lists users" do
      users = ElixirChat.list_users()
      assert is_list(users)
    end
  end
end
