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
