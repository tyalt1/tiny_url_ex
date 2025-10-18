defmodule TinyUrl.UrlTable do
  @moduledoc """
  Creates and manages an ETS table for storing URL mappings.

  ## Example
  ```
  iex> TinyUrl.UrlTable.create_table
  TinyUrl.UrlTable
  iex> TinyUrl.UrlTable.insert("https://www.google.com")
  "qV_oZw"
  iex> TinyUrl.UrlTable.get_original_url("qV_oZw")
  {:ok, "https://www.google.com"}
  ```
  """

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
