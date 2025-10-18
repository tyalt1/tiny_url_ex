# TinyUrlEx

Small implementation of tiny url using base Elixir and Phoenix

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Project details

Implment tiny_url

## Create new URL API

Request POST
```json
{
    "url": "https://google.come"
}
```

Response 201 (Created)
```json
{
    "url": "https://google.come",
    "code": "qV_oZw"
}
```

## URL lookup API

Request Get /:id
```
GET localhost:4000/qV_oZw
```

Response 301 (Redirect)

## Tutorial

### Create Phoenix project

```bash
# install Hex (Elixir package manager)
mix local.hex

# install Phoenix project creation script
mix archive.install hex phx_new

# create Phoenix project
# because this will be an API server, we don't need things like HTML, JS, etc
# we will also use ETS for a database/cache so we won't need Ecto either
mix phx.new tiny_url_ex --no-assets --no-dashboard --no-ecto --no-gettext --no-html --no-live --no-mailer

# enter project
cd tiny_url_ex/
```

### Create table logic

Create file `lib/tiny_url_ex/url_table.ex`
```elixir
defmodule TinyUrl.UrlTable do
  alias :ets, as: ETS

  def create_table do
    ETS.new(__MODULE__, [:named_table, :public, read_concurrency: true])
  end

  @spec insert(String.t()) :: String.t()
  def insert(original_url) do
    short_code = :crypto.strong_rand_bytes(4) |> Base.url_encode64(padding: false)
    insert(short_code, original_url)
  end

  @spec insert(String.t(), String.t()) :: String.t()
  def insert(short_code, original_url) do
    ETS.insert(__MODULE__, {short_code, original_url})
    short_code
  end

  @spec get_original_url(String.t()) :: {:ok, String.t()} | :error
  def get_original_url(short_code) do
    case ETS.lookup(__MODULE__, short_code) do
      [{^short_code, original_url}] -> {:ok, original_url}
      [] -> :error
    end
  end
end
```

Example usage
```elixir
iex> TinyUrl.UrlTable.create_table
TinyUrl.UrlTable
iex> TinyUrl.UrlTable.insert("https://www.google.com")
"qV_oZw"
iex> TinyUrl.UrlTable.get_original_url("qV_oZw")
{:ok, "https://www.google.com"}
```

Add `TinyUrl.UrlTable.create_table` to `start` function in `lib/tiny_url_ex/application.ex` to have the table creation performed when the server is started.

### Creating the API

Create the controller in `lib\tiny_url_ex_web\controllers\url.ex`
```elixir
defmodule TinyUrlExWeb.URLController do
  use TinyUrlExWeb, :controller

  alias TinyUrl.UrlTable

  def create(conn, %{"url" => original_url}) do
    short_code = UrlTable.insert(original_url)

    conn
    |> put_status(:created) # return 201 Created
    |> json(%{url: original_url, code: short_code})
  end

  def show(conn, %{"id" => short_code}) do
    case UrlTable.get_original_url(short_code) do
      {:ok, original_url} ->
        conn
        |> redirect(external: original_url)

      :error ->
        conn
        |> put_status(:not_found) # return 404 Not Found
        |> text("URL not found")
    end
  end
end
```

Add these two routes to the `lib\tiny_url_ex_web\router.ex` file.
```elixir
scope "/", TinyUrlExWeb do
    get "/:id", URLController, :show
end

scope "/api", TinyUrlExWeb do
    pipe_through :api

    post "/create", URLController, :create
end
```

Verify the routes are impelementy correctly by running `mix phx.routes`
```bash
$ mix phx.routes
  GET   /:id         TinyUrlExWeb.URLController :show
  POST  /api/create  TinyUrlExWeb.URLController :create
```

Now run the server and test it with `curl`
```bash
$ mix phx.server
$ curl -X POST -d '{"url": "https://www.google.com/"}' localhost:4000/api/create
# go to localhost:4000/<code> (where <code> is the value in the response)
```
