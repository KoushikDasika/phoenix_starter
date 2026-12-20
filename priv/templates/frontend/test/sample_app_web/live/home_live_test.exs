defmodule SampleAppWeb.HomeLiveTest do
  use SampleAppWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "tracks the count reported by the island", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")
    assert has_element?(view, "#counter[data-name=Counter]")

    view |> element("#counter") |> render_hook("counter_changed", %{"count" => 3})

    assert has_element?(view, "#server-count", "3")
  end
end
