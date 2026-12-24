defmodule Loginator.BasicAuth do
  @moduledoc """
  HTTP Basic authentication ([RFC 7617](https://www.rfc-editor.org/rfc/rfc7617)).

  This module reads and builds the header values used by the scheme. Looking up
  users and checking passwords is left to the application.

  Basic credentials are encoded, not encrypted, so only use them over HTTPS.

  ## Example

  A function plug protecting an endpoint with fixed credentials:

      import Plug.Conn

      def basic_auth(conn, _opts) do
        with [header] <- get_req_header(conn, "authorization"),
             {:ok, {username, password}} <- Loginator.BasicAuth.parse(header),
             true <- valid?(username, password) do
          assign(conn, :current_user, username)
        else
          _ ->
            conn
            |> put_resp_header("www-authenticate", Loginator.BasicAuth.challenge("My App"))
            |> send_resp(401, "Unauthorized")
            |> halt()
        end
      end

      defp valid?(username, password) do
        # Compare both values in constant time, whatever the first result is.
        valid_username? = Plug.Crypto.secure_compare(username, expected_username())
        valid_password? = Plug.Crypto.secure_compare(password, expected_password())
        valid_username? and valid_password?
      end
  """

  @type credentials :: {username :: String.t(), password :: String.t()}

  @doc """
  Extracts the credentials from an `Authorization` header value.

  Returns `{:error, :unsupported_scheme}` if the header does not use the Basic
  scheme, and `{:error, :malformed_credentials}` if its credentials are invalid.

  ## Examples

      iex> Loginator.BasicAuth.parse("Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
      {:ok, {"Aladdin", "open sesame"}}

      iex> Loginator.BasicAuth.parse("Bearer token")
      {:error, :unsupported_scheme}

  """
  @spec parse(String.t()) ::
          {:ok, credentials()} | {:error, :unsupported_scheme | :malformed_credentials}
  def parse(header) when is_binary(header) do
    [scheme | rest] = String.split(header, " ", parts: 2)

    if String.downcase(scheme, :ascii) == "basic" do
      rest |> Enum.join() |> String.trim(" ") |> decode()
    else
      {:error, :unsupported_scheme}
    end
  end

  @doc """
  Builds an `Authorization` header value.

  Raises `ArgumentError` if the username contains a colon, or if either value
  contains control characters or is not valid UTF-8.

  ## Examples

      iex> Loginator.BasicAuth.encode("Aladdin", "open sesame")
      "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ=="

  """
  @spec encode(String.t(), String.t()) :: String.t()
  def encode(username, password) when is_binary(username) and is_binary(password) do
    if String.contains?(username, ":") do
      raise ArgumentError, "username must not contain a colon"
    end

    credentials = username <> ":" <> password

    if not valid_text?(credentials) do
      raise ArgumentError, "credentials must be valid UTF-8 without control characters"
    end

    "Basic " <> Base.encode64(credentials)
  end

  @doc """
  Builds the `WWW-Authenticate` header value to send with a 401 response.

  Raises `ArgumentError` if the realm contains control characters or is not
  valid UTF-8.

  ## Examples

      iex> Loginator.BasicAuth.challenge("My App")
      ~s(Basic realm="My App", charset="UTF-8")

  """
  @spec challenge(String.t()) :: String.t()
  def challenge(realm) when is_binary(realm) do
    if not valid_text?(realm) do
      raise ArgumentError, "realm must be valid UTF-8 without control characters"
    end

    escaped = String.replace(realm, ["\\", "\""], &("\\" <> &1))
    ~s(Basic realm="#{escaped}", charset="UTF-8")
  end

  defp decode(encoded) do
    # Passwords may contain colons, so only the first one is a separator.
    with {:ok, decoded} <- Base.decode64(encoded),
         true <- valid_text?(decoded),
         [username, password] <- String.split(decoded, ":", parts: 2) do
      {:ok, {username, password}}
    else
      _ -> {:error, :malformed_credentials}
    end
  end

  defp valid_text?(text) do
    String.valid?(text) and not String.match?(text, ~r/[\x00-\x1F\x7F]/)
  end
end
