defmodule SampleAppWeb.HomeLive do
  @moduledoc """
  The home page: a LiveView that embeds one React island.
  """
  use SampleAppWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Home", count: 0)}
  end

  @impl true
  def handle_event("counter_changed", %{"count" => count}, socket) when is_integer(count) do
    {:noreply, assign(socket, count: count)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        SampleApp
        <:subtitle>
          The server has seen a count of <span id="server-count">{@count}</span>.
        </:subtitle>
      </.header>
      <.react id="counter" name="Counter" initialCount={0} />
    </Layouts.app>
    """
  end
end
