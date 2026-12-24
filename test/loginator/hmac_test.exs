defmodule Loginator.HMACTest do
  use ExUnit.Case, async: true
  doctest Loginator.HMAC

  alias Loginator.HMAC

  # RFC 4231, test case 1
  @secret String.duplicate(<<0x0B>>, 20)
  @message "Hi There"
  @signature "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7"

  test "accepts a valid signature in either case" do
    assert HMAC.verify(@message, @signature, @secret) == :ok
    assert HMAC.verify(@message, String.upcase(@signature), @secret) == :ok
  end

  test "rejects a tampered message" do
    assert HMAC.verify("Hi there", @signature, @secret) == {:error, :invalid_signature}
  end

  test "rejects a wrong secret" do
    assert HMAC.verify(@message, @signature, "wrong") == {:error, :invalid_signature}
  end

  test "rejects malformed signatures" do
    truncated = binary_part(@signature, 0, 62)

    for signature <- ["", "not hex", truncated, @signature <> "00"] do
      assert HMAC.verify(@message, signature, @secret) == {:error, :invalid_signature}
    end
  end

  test "does not accept an empty secret" do
    assert_raise FunctionClauseError, fn -> HMAC.verify(@message, @signature, "") end
  end
end
