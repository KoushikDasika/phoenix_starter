defmodule PhoenixStarter.Credo.Tests.NoGlobalStateInTests do
  @moduledoc """
  Tests must not create process- or VM-global state.

  Global state leaks between async tests. Only the configured kinds are
  rejected; per-test configuration (Mox local mode, setup blocks) is fine.
  """

  use Credo.Check,
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Do not use global state in tests.

      Prefer per-test configuration and injected fixtures over `System.put_env`,
      `:persistent_term`, named ETS tables, process registration, or
      `Mox.set_mox_global/1`.
      """
    ]

  alias Credo.SourceFile

  @kinds %{
    system_env: [{System, :put_env}, {System, :delete_env}, {System, :unset_env}],
    persistent_term: [{:persistent_term, :put}, {:persistent_term, :erase}],
    named_ets: [{:ets, :new}],
    register: [{Process, :register}],
    mox_global: [{Mox, :set_mox_global}]
  }

  @doc false
  def run(%SourceFile{} = source_file, params) do
    kinds = fetch_kinds(params)

    if test_file?(source_file.filename) do
      issue_meta = IssueMeta.for(source_file, params)

      source_file
      |> SourceFile.ast()
      |> Macro.prewalk([], &collect(&1, &2, kinds))
      |> elem(0)
      |> Enum.map(fn {meta, kind} ->
        format_issue(issue_meta,
          message: "Do not use global state (#{kind}) in tests.",
          line: meta[:line],
          column: meta[:column]
        )
      end)
    else
      []
    end
  end

  defp collect({:., meta, [target, fun]} = node, acc, kinds) do
    case find_kind({module_name(target), fun}, kinds) do
      nil -> {acc, node}
      kind -> {[{meta, kind} | acc], node}
    end
  end

  defp collect(node, acc, _kinds), do: {acc, node}

  defp module_name({:__aliases__, _, [mod]}), do: mod
  defp module_name(other), do: other

  defp find_kind(pair, kinds) do
    Enum.find_value(kinds, fn kind ->
      if pair in Map.fetch!(@kinds, kind), do: kind
    end)
  end

  defp test_file?(filename), do: String.starts_with?(filename, "test/")

  # Credo hands checks their config as a keyword list or a map depending on how
  # the check was enabled; accept both and fall back to every kind.
  defp fetch_kinds(params) when is_list(params),
    do: Keyword.get(params, :kinds, Map.keys(@kinds))

  defp fetch_kinds(params) when is_map(params),
    do: Map.get(params, :kinds, Map.keys(@kinds))

  defp fetch_kinds(_params), do: Map.keys(@kinds)
end
