defmodule PasteClient do
  @moduledoc """
  Client of the paste service of `greenhouse-sandbox`.

  Each function takes the service's base URL, such as `"http://localhost:4000"`.
  """

  @doc "Creates a paste and returns its id."
  @spec create(String.t(), String.t()) :: {:ok, String.t()} | {:error, term()}
  def create(base_url, content) do
    request =
      {url(base_url, "/pastes"), [], ~c"application/json", JSON.encode!(%{content: content})}

    case send_request(:post, request) do
      {:ok, 201, body} -> {:ok, JSON.decode!(body)["id"]}
      other -> error(other)
    end
  end

  @doc "Reads the content of the paste `id`."
  @spec fetch(String.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found | term()}
  def fetch(base_url, id) do
    case send_request(:get, {url(base_url, "/pastes/" <> id), []}) do
      {:ok, 200, body} -> {:ok, body}
      other -> error(other)
    end
  end

  @doc "Deletes the paste `id`."
  @spec delete(String.t(), String.t()) :: :ok | {:error, :not_found | term()}
  def delete(base_url, id) do
    case send_request(:delete, {url(base_url, "/pastes/" <> id), []}) do
      {:ok, 204, _body} -> :ok
      other -> error(other)
    end
  end

  defp url(base_url, path), do: String.to_charlist(base_url <> path)

  defp send_request(method, request) do
    case :httpc.request(method, request, [], body_format: :binary) do
      {:ok, {{_version, status, _reason}, _headers, body}} -> {:ok, status, body}
      {:error, reason} -> {:error, reason}
    end
  end

  defp error({:ok, 404, _body}), do: {:error, :not_found}
  defp error({:ok, status, _body}), do: {:error, {:status, status}}
  defp error({:error, reason}), do: {:error, reason}
end
