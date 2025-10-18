defmodule TinyUrlExWeb.Router do
  use TinyUrlExWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", TinyUrlExWeb do
    get "/:id", URLController, :show
  end

  scope "/api", TinyUrlExWeb do
    pipe_through :api

    post "/create", URLController, :create
  end
end
