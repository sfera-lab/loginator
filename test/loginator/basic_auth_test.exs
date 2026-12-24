defmodule Loginator.BasicAuthTest do
  use ExUnit.Case, async: true
  doctest Loginator.BasicAuth

  alias Loginator.BasicAuth

  describe "parse/1" do
    test "matches the scheme case-insensitively" do
      for scheme <- ["basic", "BASIC", "bAsIc"] do
        header = scheme <> " " <> Base.encode64("user:pass")
        assert BasicAuth.parse(header) == {:ok, {"user", "pass"}}
      end
    end

    test "splits on the first colon only" do
      assert parse_raw("user:pa:ss:") == {:ok, {"user", "pa:ss:"}}
    end

    test "accepts empty usernames and passwords" do
      assert parse_raw(":pass") == {:ok, {"", "pass"}}
      assert parse_raw("user:") == {:ok, {"user", ""}}
    end

    test "rejects other schemes" do
      for header <- ["", "Bearer abc", "Basically abc"] do
        assert BasicAuth.parse(header) == {:error, :unsupported_scheme}
      end
    end

    test "rejects missing or invalid Base64" do
      for header <- ["Basic", "Basic ", "Basic not-base64!"] do
        assert BasicAuth.parse(header) == {:error, :malformed_credentials}
      end
    end

    test "rejects malformed decoded credentials" do
      for raw <- ["no colon", "user:pa\nss", "user:\d", <<"user:", 0xFF>>] do
        assert parse_raw(raw) == {:error, :malformed_credentials}
      end
    end
  end

  describe "encode/2" do
    test "round-trips through parse/1" do
      assert BasicAuth.parse(BasicAuth.encode("josé", "pä:ss")) == {:ok, {"josé", "pä:ss"}}
    end

    test "rejects values that cannot be represented" do
      assert_raise ArgumentError, fn -> BasicAuth.encode("us:er", "pass") end
      assert_raise ArgumentError, fn -> BasicAuth.encode("user", "pa\0ss") end
      assert_raise ArgumentError, fn -> BasicAuth.encode("user", <<0xFF>>) end
    end
  end

  describe "challenge/1" do
    test "escapes quotes and backslashes in the realm" do
      assert BasicAuth.challenge(~S(a "b" \c)) ==
               ~S(Basic realm="a \"b\" \\c", charset="UTF-8")
    end

    test "rejects control characters" do
      assert_raise ArgumentError, fn -> BasicAuth.challenge("app\r\nx-injected: 1") end
    end
  end

  defp parse_raw(raw), do: BasicAuth.parse("Basic " <> Base.encode64(raw))
end
