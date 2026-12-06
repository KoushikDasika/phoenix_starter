defmodule PhoenixStarter.Credo.Tests.NoGlobalStateInTestsTest do
  use ExUnit.Case, async: true

  alias Credo.SourceFile
  alias PhoenixStarter.Credo.Tests.NoGlobalStateInTests

  defp run_on(code, filename \\ "test/example_test.exs") do
    code
    |> SourceFile.parse(filename)
    |> NoGlobalStateInTests.run([])
  end

  test "flags System.put_env in a test file" do
    assert [issue] =
             run_on("""
             test "leaks" do
               System.put_env("KEY", "value")
             end
             """)

    assert issue.message =~ "system_env"
  end

  test "flags persistent_term and named ets" do
    issues =
      run_on("""
      :persistent_term.put(:key, 1)
      :ets.new(:table, [:named_table])
      """)

    assert [_put_all_env, _delete_env] = issues
  end

  test "flags Mox.set_mox_global" do
    assert [%{message: message}] = run_on("Mox.set_mox_global()")
    assert message =~ "mox_global"
  end

  test "allows per-test configuration" do
    assert run_on("""
           setup do
             Mox.set_mox_from_context(context)
             :ok
           end
           """) == []
  end

  test "ignores files outside test/" do
    assert run_on("System.put_env(\"KEY\", \"v\")", "lib/phoenix_starter.ex") == []
  end
end
