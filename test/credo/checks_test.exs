defmodule PhoenixStarter.ChecksTest do
  use PhoenixStarter.CheckCase, async: true

  alias SampleApp.Credo.{AsyncTests, NoGlobalStateInTests, NoUnsupervisedProcesses}

  describe "AsyncTests" do
    for code <- ["use ExUnit.Case", "use ExUnit.Case, async: false", "use MyApp.DataCase"] do
      test "reports `#{code}`" do
        assert [_trigger] = triggers(AsyncTests, unquote(code), "test/a_test.exs")
      end
    end

    for code <- ["use ExUnit.Case, async: true", "use MyAppWeb.ConnCase, async: true"] do
      test "allows `#{code}`" do
        assert triggers(AsyncTests, unquote(code), "test/a_test.exs") == []
      end
    end

    test "ignores case templates" do
      assert triggers(AsyncTests, "use ExUnit.CaseTemplate", "test/support/data_case.ex") == []
    end
  end

  describe "NoGlobalStateInTests" do
    for code <- [
          "Application.put_env(:a, :b, 1)",
          "Application.delete_env(:a, :b)",
          ~s|System.put_env("A", "1")|,
          ":persistent_term.put(:a, 1)",
          "Process.register(self(), :a)",
          ":ets.new(:a, [:named_table])",
          "Mox.set_mox_global()"
        ] do
      test "reports `#{code}`" do
        assert [_trigger] = triggers(NoGlobalStateInTests, unquote(code), "test/a_test.exs")
      end
    end

    for code <- [
          "Application.get_env(:a, :b)",
          ~s|System.get_env("A")|,
          ":ets.new(:a, [:private])",
          "Process.put(:a, 1)"
        ] do
      test "allows `#{code}`" do
        assert triggers(NoGlobalStateInTests, unquote(code), "test/a_test.exs") == []
      end
    end

    test "only applies to tests" do
      code = "Application.put_env(:a, :b, 1)"
      assert triggers(NoGlobalStateInTests, code, "lib/a.ex") == []
    end
  end

  describe "NoUnsupervisedProcesses" do
    for code <- [
          "spawn(fn -> :ok end)",
          "spawn_link(fn -> :ok end)",
          "Kernel.spawn(fn -> :ok end)",
          "Task.start(fn -> :ok end)",
          "def go, do: spawn(fn -> :ok end)"
        ] do
      test "reports `#{code}`" do
        assert [_trigger] = triggers(NoUnsupervisedProcesses, unquote(code), "lib/a.ex")
      end
    end

    for code <- [
          "spawn = 1",
          "def spawn(a), do: a",
          "Task.Supervisor.start_child(sup, fn -> :ok end)",
          "Task.async(fn -> :ok end)"
        ] do
      test "allows `#{code}`" do
        assert triggers(NoUnsupervisedProcesses, unquote(code), "lib/a.ex") == []
      end
    end
  end
end
