defmodule PhoenixStarter.Credo.Design.TestAsyncCheck do
  @moduledoc """
  Requires ExUnit test modules to opt into async execution.

  Async tests run in parallel and must not share global state. Requiring an
  explicit `async: true` on every `use ExUnit.Case` keeps that contract visible
  at the module boundary instead of relying on the ExUnit default.
  """

  use Credo.Check,
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Every ExUnit test module must opt into parallel execution.

      Write `use ExUnit.Case, async: true`. A module that omits it (or sets
      `async: false`) silently serializes the suite and hides shared-state bugs.
      """
    ]

  alias Credo.SourceFile

  @doc false
  def run(%SourceFile{} = source_file, params) do
    issue_meta = IssueMeta.for(source_file, params)

    source_file
    |> SourceFile.ast()
    |> Macro.prewalk([], &collect/2)
    |> elem(0)
    |> Enum.map(fn meta ->
      format_issue(issue_meta,
        message: "ExUnit test module must use `async: true`.",
        line: meta[:line],
        column: meta[:column]
      )
    end)
  end

  defp collect({:use, meta, [target, opts]} = node, acc) do
    if ex_unit_case?(target) and not async?(opts) do
      {[meta | acc], node}
    else
      {acc, node}
    end
  end

  defp collect({:use, meta, [target]} = node, acc) do
    if ex_unit_case?(target) do
      {[meta | acc], node}
    else
      {acc, node}
    end
  end

  defp collect(node, acc), do: {acc, node}

  defp ex_unit_case?({:__aliases__, _, [:ExUnit, :Case]}), do: true
  defp ex_unit_case?(_), do: false

  defp async?(opts) when is_list(opts), do: Keyword.get(opts, :async) == true
  defp async?(_), do: false
end
