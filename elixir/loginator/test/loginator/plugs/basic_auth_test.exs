defmodule Loginator.Plugs.BasicAuthTest do
  use ExUnit.Case, async: true

  import Plug.Test
  import Plug.Conn
  import Plug.BasicAuth, only: [encode_basic_auth: 2]

  alias Loginator.Plugs.BasicAuth

  defp call(opts, credentials \\ nil) do
    conn = conn(:get, "/")

    conn =
      if credentials do
        {user, pass} = credentials
        put_req_header(conn, "authorization", encode_basic_auth(user, pass))
      else
        conn
      end

    BasicAuth.call(conn, BasicAuth.init(opts))
  end

  describe "inline credentials" do
    test "allows request with correct credentials" do
      conn = call([username: "admin", password: "secret"], {"admin", "secret"})
      refute conn.halted
    end

    test "halts request with wrong password" do
      conn = call([username: "admin", password: "secret"], {"admin", "wrong"})
      assert conn.halted
      assert conn.status == 401
    end

    test "halts request with no credentials" do
      conn = call(username: "admin", password: "secret")
      assert conn.halted
      assert conn.status == 401
    end
  end

  describe "app config credentials" do
    setup do
      Application.put_env(:loginator, __MODULE__, username: "cfg_user", password: "cfg_pass")
      on_exit(fn -> Application.delete_env(:loginator, __MODULE__) end)
    end

    test "allows request with correct credentials from config" do
      conn = call([app: :loginator, key: __MODULE__], {"cfg_user", "cfg_pass"})
      refute conn.halted
    end

    test "halts request with wrong credentials" do
      conn = call([app: :loginator, key: __MODULE__], {"cfg_user", "wrong"})
      assert conn.halted
      assert conn.status == 401
    end
  end
end
