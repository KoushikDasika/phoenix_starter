defmodule PhoenixStarter.Credo.Design.TestAsyncCheckTest do
  use ExUnit.Case, async: true

  alias Credo.SourceFile
  alias PhoenixStarter.Credo.Design.TestAsyncCheck

  defp run_on(code, filename \\ "test/example_test.exs") do
    code
    |> SourceFile.parse(filename)
    |> TestAsyncCheck.run([])
  end

  test "flags use ExUnit.Case without async" do
    assert [issue] = run_on("use ExUnit.Case")
    assert issue.message =~ "async: true"
  end

  test "flags use ExUnit.Case with async false" do
    assert [_issue] = run_on("use ExUnit.Case, async: false")
  end

  test "allows use ExUnit.Case with async true" do
    assert run_on("use ExUnit.Case, async: true") == []
  end

  test "ignores other use calls" do
    assert run_on("use Phoenix.Component") == []
  end
end
