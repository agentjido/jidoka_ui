defmodule Northline.ServiceNoticeController do
  use Phoenix.Controller, formats: [:html]

  alias Northline.ServiceNotice

  def not_found(conn, _params), do: reply(conn, 404, :not_found)
  def server_error(conn, _params), do: reply(conn, 500, :server_error)
  def maintenance(conn, _params), do: reply(conn, 503, :maintenance)

  defp reply(conn, status, kind) do
    conn = fetch_query_params(conn)

    content =
      kind |> ServiceNotice.document(conn.query_params["mode"]) |> Phoenix.HTML.Safe.to_iodata()

    conn
    |> put_status(status)
    |> put_resp_header("cache-control", "no-store")
    |> html(content)
  end
end
