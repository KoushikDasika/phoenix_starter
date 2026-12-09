defmodule PhoenixStarter.Credo.Tests.NoApplicationPutEnvInTests do
  @moduledoc """
  Tests must not mutate the application environment.

  `Application.put_env/3`, `put_all_env/1` and `delete_env/2` leak state between
  tests and across the VM, which breaks async test isolation. Config reads are
  fine; only these mutations are rejected, anywhere under `test/` (including
  `test/support` and `test_helper.exs`).
  """

  use Credo.Check,
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Do not mutate the application environment inside tests.

      Use per-test configuration (for example `Mox` or explicit setup) instead of
      `Application.put_env/3`, `put_all_env/1` or `delete_env/2`.
      """
    ]

  alias Credo.SourceFile

  @forbidden [:put_env, :put_all_env, :delete_env]

  @doc false
  def run(%SourceFile{} = source_file, params) do
    if test_file?(source_file.filename) do
      issue_meta = IssueMeta.for(source_file, params)

      source_file
      |> SourceFile.ast()
      |> Macro.prewalk([], &collect/2)
      |> elem(0)
      |> Enum.map(fn {meta, fun} ->
        format_issue(issue_meta,
          message: "Do not mutate the application environment in tests (Application.#{fun}).",
          line: meta[:line],
          column: meta[:column]
        )
      end)
    else
      []
    end
  end

  defp collect({:., meta, [:Application, fun]} = node, acc) when fun in @forbidden do
    {[{meta, fun} | acc], node}
  end

  defp collect(node, acc), do: {acc, node}

  defp test_file?(filename) do
    String.starts_with?(filename, "test/")
  end
end
