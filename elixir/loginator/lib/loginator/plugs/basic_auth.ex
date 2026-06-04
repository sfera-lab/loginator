defmodule Loginator.Plugs.BasicAuth do
  @moduledoc """
  A Plug for HTTP Basic Authentication.

  Credentials can be provided inline or read from application config at runtime.

  ## Options

  With inline credentials:

    * `:username` - the expected username (string)
    * `:password` - the expected password (string)

  With runtime application config:

    * `:app` - the OTP application to read config from (atom)
    * `:key` - the config key within the application (atom)

  When `:app` and `:key` are used, credentials are fetched on every request via
  `Application.get_env/3`, so runtime config changes take effect immediately.

  ## Examples

      plug Loginator.Plugs.BasicAuth, username: "admin", password: "secret"

      plug Loginator.Plugs.BasicAuth, app: :my_app, key: MyApp.AdminPanel

  For the second form, add to your config:

      config :my_app, MyApp.AdminPanel,
        username: "admin",
        password: "secret"

  """

  @behaviour Plug

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, app: app, key: key) do
    conf = Application.get_env(app, key, [])
    username = Keyword.get(conf, :username)
    password = Keyword.get(conf, :password)
    Plug.BasicAuth.basic_auth(conn, username: username, password: password)
  end

  def call(conn, opts) do
    Plug.BasicAuth.basic_auth(conn, opts)
  end
end
