defmodule PhoenixStarter.Credo.Design.RawSpawnCheck do
  @moduledoc """
  Rejects unsupervised process spawning.

  Bare `spawn/3`, `spawn_link/1` and `Task.start*` create processes outside the
  supervision tree, so a crash is unrecoverable and shutdown is unmanaged. Use a
  supervised process (GenServer, Task.Supervisor, DynamicSupervisor) instead.
  """

  use Credo.Check,
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Do not spawn processes outside a supervision tree.

      Use a supervised process (GenServer, Task.Supervisor, DynamicSupervisor)
      so crashes are recovered and shutdown is managed.
      """
    ]

  alias Credo.SourceFile

  @bare [:spawn, :spawn_link, :spawn_monitor]
  @dotted [{Task, :start}, {Task, :start_link}]

  @doc false
  def run(%SourceFile{} = source_file, params) do
    issue_meta = IssueMeta.for(source_file, params)

    source_file
    |> SourceFile.ast()
    |> Macro.prewalk([], &collect/2)
    |> elem(0)
    |> Enum.map(fn {meta, fun} ->
      format_issue(issue_meta,
        message: "Unsupervised process spawn (#{inspect(fun)}); use a supervised process.",
        line: meta[:line],
        column: meta[:column]
      )
    end)
  end

  defp collect({fun, meta, _args}, acc) when fun in @bare, do: {[{meta, fun} | acc], {fun, meta, []}}
  defp collect({:., meta, [target, fun]} = node, acc) do
    if {module_name(target), fun} in @dotted do
      {[{meta, fun} | acc], node}
    else
      {acc, node}
    end
  end

  defp collect(node, acc), do: {acc, node}

  defp module_name({:__aliases__, _, [mod]}), do: mod
  defp module_name(other), do: other
end
