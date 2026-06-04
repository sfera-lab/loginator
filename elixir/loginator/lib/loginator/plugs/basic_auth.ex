defmodule Loginator.Plugs.BasicAuth do
  @moduledoc """
  A Plug for HTTP Basic Authentication backed by runtime application config.

  Credentials are read on every request via `Application.get_env/3`, so they
  can be changed without redeploying the application.

  For inline credentials, use `Plug.BasicAuth` directly.

  ## Options

    * `:app` - the OTP application to read config from (atom)
    * `:key` - the config key within the application (atom)

  ## Example

      plug Loginator.Plugs.BasicAuth, app: :my_app, key: MyApp.AdminPanel

  And in your config:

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
end
