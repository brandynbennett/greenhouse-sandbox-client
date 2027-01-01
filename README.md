# greenhouse-sandbox-client

An Elixir client of the paste service in [greenhouse-sandbox](https://github.com/brandynbennett/greenhouse-sandbox). The two repos exist to exercise [Greenhouse](https://github.com/brandynbennett/greenhouse) end to end. Do not use it for anything else.

## API

`PasteClient` has one function for each request of the service. Each takes the service's base URL.

## Develop

```shell
mix deps.get
mix test
```

The tests run without the service. CI runs `mix format --check-formatted`, `mix credo --strict` and `mix test`. The `ci` check is required on `main`.
