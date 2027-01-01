defmodule PasteClientTest do
  use ExUnit.Case, async: true

  # A server that answers one request with `status` and `body`, and sends the request line here.
  defp serve(status, body) do
    {:ok, listener} = :gen_tcp.listen(0, [:binary, packet: :http_bin, active: false])
    {:ok, port} = :inet.port(listener)
    test = self()

    spawn_link(fn ->
      {:ok, socket} = :gen_tcp.accept(listener)
      {:ok, {:http_request, method, {:abs_path, path}, _version}} = :gen_tcp.recv(socket, 0)
      send(test, {:request, method, path})
      read_headers(socket, 0)

      :ok =
        :gen_tcp.send(socket, [
          "HTTP/1.1 #{status} Reply\r\n",
          "content-length: #{byte_size(body)}\r\nconnection: close\r\n\r\n",
          body
        ])

      :gen_tcp.close(socket)
    end)

    "http://127.0.0.1:#{port}"
  end

  # Reads to the end of the request, so that closing the socket does not reset the connection.
  defp read_headers(socket, length) do
    case :gen_tcp.recv(socket, 0) do
      {:ok, {:http_header, _, :"Content-Length", _, value}} ->
        read_headers(socket, String.to_integer(value))

      {:ok, {:http_header, _, _, _, _}} ->
        read_headers(socket, length)

      {:ok, :http_eoh} when length > 0 ->
        :ok = :inet.setopts(socket, packet: :raw)
        {:ok, _body} = :gen_tcp.recv(socket, length)

      {:ok, :http_eoh} ->
        :ok
    end
  end

  test "create/2 returns the id of the new paste" do
    url = serve(201, ~s({"id":"abc"}))

    assert PasteClient.create(url, "hello") == {:ok, "abc"}
    assert_received {:request, :POST, "/pastes"}
  end

  test "fetch/2 returns the content" do
    url = serve(200, "hello")

    assert PasteClient.fetch(url, "abc") == {:ok, "hello"}
    assert_received {:request, :GET, "/pastes/abc"}
  end

  test "fetch/2 reports a missing paste" do
    assert PasteClient.fetch(serve(404, ""), "abc") == {:error, :not_found}
  end

  test "delete/2 deletes the paste" do
    url = serve(204, "")

    assert PasteClient.delete(url, "abc") == :ok
    assert_received {:request, :DELETE, "/pastes/abc"}
  end

  test "delete/2 reports a missing paste" do
    url = serve(404, "")

    assert PasteClient.delete(url, "abc") == {:error, :not_found}
    assert_received {:request, :DELETE, "/pastes/abc"}
  end
end
