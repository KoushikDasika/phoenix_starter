defmodule PhoenixStarterWeb.HomeLive do
  @moduledoc """
  The home page: a LiveView/HEEx shell owning one React counter island.
  """
  use PhoenixStarterWeb, :live_view

  import LiveReact

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, last_count: 0)}
  end

  @impl true
  def handle_event("counter_changed", %{"count" => count}, socket) when is_integer(count) do
    {:noreply, assign(socket, last_count: count)}
  end

  def handle_event(_event, _params, socket) do
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="mx-auto flex max-w-2xl flex-col gap-6 p-8">
      <h1 class="text-3xl font-semibold">Phoenix Starter</h1>
      <p class="text-sm text-neutral-600">
        Server count: <span id="server-count" class="font-semibold">{@last_count}</span>
      </p>
      <.react name="Counter" initialCount={@last_count} />
    </main>
    """
  end
end
