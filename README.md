# Loginator

Loginator is a library for managing user authentication and authorization in Elixir.

## Installation

```elixir
def deps do
  [
    {:loginator, "~> 0.1.0"}
  ]
end
```

## Usage

### HTTP Basic authentication

```elixir
Loginator.BasicAuth.parse("Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
#=> {:ok, {"Aladdin", "open sesame"}}

Loginator.BasicAuth.challenge("My App")
#=> "Basic realm=\"My App\", charset=\"UTF-8\""
```

See the `Loginator.BasicAuth` docs for an example that protects a Plug endpoint.
Only use Basic authentication over HTTPS.

[Documentation available on HexDocs](https://hexdocs.pm/loginator)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.