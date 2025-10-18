defmodule TinyUrlExWeb.Router do
  use TinyUrlExWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", TinyUrlExWeb do
    pipe_through :api
  end
end
