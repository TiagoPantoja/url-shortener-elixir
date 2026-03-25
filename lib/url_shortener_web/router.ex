defmodule UrlShortenerWeb.Router do
  use UrlShortenerWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :browser do
    plug :accepts, ["html", "json"]
  end

  scope "/api", UrlShortenerWeb do
    pipe_through :api

    post "/links", LinkController, :create
  end

  scope "/", UrlShortenerWeb do
    pipe_through :browser

    get "/:hash", LinkController, :show
  end

  if Application.compile_env(:url_shortener, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: UrlShortenerWeb.Telemetry
    end
  end
end
