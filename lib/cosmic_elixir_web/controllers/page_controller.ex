defmodule CosmicElixirWeb.PageController do
  use CosmicElixirWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
