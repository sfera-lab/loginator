defmodule Loginator.HMAC do
  @moduledoc """
  Validation of hex-encoded HMAC-SHA256 signatures.

  A valid signature proves that the message was signed with the shared secret
  and was not altered. It does not prove freshness, so callers must handle
  replay protection themselves.
  """

  @mac_size 32

  @doc """
  Verifies that `signature` is the HMAC-SHA256 of `message` under `secret`.

  The signature is hex-encoded, in either case. Pass the message exactly as it
  was received, since re-encoding it can change its bytes. Malformed signatures
  return the same error as mismatched ones, and the comparison is constant-time.

  The secret must not be empty.

  ## Examples

      iex> signature = "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843"
      iex> Loginator.HMAC.verify("what do ya want for nothing?", signature, "Jefe")
      :ok
      iex> Loginator.HMAC.verify("another message", signature, "Jefe")
      {:error, :invalid_signature}

  """
  @spec verify(binary(), binary(), binary()) :: :ok | {:error, :invalid_signature}
  def verify(message, signature, secret)
      when is_binary(message) and is_binary(signature) and is_binary(secret) and secret != "" do
    expected = :crypto.mac(:hmac, :sha256, secret, message)

    # hash_equals/2 raises when the sizes differ, so check the size first.
    with {:ok, mac} when byte_size(mac) == @mac_size <- Base.decode16(signature, case: :mixed),
         true <- :crypto.hash_equals(expected, mac) do
      :ok
    else
      _ -> {:error, :invalid_signature}
    end
  end
end
