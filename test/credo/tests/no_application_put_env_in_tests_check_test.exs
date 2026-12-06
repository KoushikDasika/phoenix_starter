defmodule PhoenixStarter.Credo.Tests.NoApplicationPutEnvInTestsTest do
  use ExUnit.Case, async: true

  alias Credo.SourceFile
  alias PhoenixStarter.Credo.Tests.NoApplicationPutEnvInTests

  defp run_on(code, filename \\ "test/phoenix_starter_test.exs") do
    code
    |> SourceFile.parse(filename)
    |> NoApplicationPutEnvInTests.run([])
  end

  test "flags Application.put_env in a test file" do
    assert [issue] =
             run_on("""
             defmodule SampleTest do
               test "leaks" do
                 Application.put_env(:phoenix_starter, :key, 1)
               end
             end
             """)

    assert issue.message =~ "put_env"
  end

  test "flags put_all_env and delete_env too" do
    issues =
      run_on("""
      Application.put_all_env([])
      Application.delete_env(:phoenix_starter, :key)
      """)

    assert [_put_all_env, _delete_env] = issues
  end

  test "allows config reads in tests" do
    assert run_on("""
           Application.get_env(:phoenix_starter, :key)
           """) == []
  end

  test "ignores files outside test/" do
    assert run_on("Application.put_env(:a, :b, 1)", "lib/phoenix_starter.ex") == []
  end
end
