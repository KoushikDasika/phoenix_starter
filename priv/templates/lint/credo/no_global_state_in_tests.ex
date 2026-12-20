defmodule SampleApp.Credo.NoGlobalStateInTests do
  @moduledoc false

  use Credo.Check,
    id: "SA0002",
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Tests must not change state that other tests can see.

      The application and system environment, persistent terms, registered names,
      named ETS tables and global mocks are shared by every test running at the
      same time. Pass the value in as an argument or option instead.
      """
    ]

  @shared [
    {Application, [:put_env, :put_all_env, :delete_env]},
    {System, [:put_env, :delete_env]},
    {:persistent_term, [:put, :erase]},
    {Process, [:register]},
    {Mox, [:set_mox_global]}
  ]

  @impl true
  def run(%SourceFile{} = source_file, params) do
    if source_file.filename |> Path.split() |> Enum.member?("test") do
      issue_meta = IssueMeta.for(source_file, params)
      Credo.Code.prewalk(source_file, &collect(&1, &2, issue_meta))
    else
      []
    end
  end

  defp collect({{:., meta, [target, fun]}, _, args} = ast, issues, issue_meta)
       when is_atom(fun) do
    module = module(target)

    if fun in (List.keyfind(@shared, module, 0, {module, []}) |> elem(1)) or
         named_table?(module, fun, args) do
      issue =
        format_issue(issue_meta,
          message: "#{inspect(module)}.#{fun} changes state shared between tests.",
          trigger: to_string(fun),
          line_no: meta[:line]
        )

      {ast, [issue | issues]}
    else
      {ast, issues}
    end
  end

  defp collect(ast, issues, _issue_meta), do: {ast, issues}

  defp named_table?(:ets, :new, [_name, opts]) when is_list(opts), do: :named_table in opts
  defp named_table?(_module, _fun, _args), do: false

  defp module({:__aliases__, _, parts}), do: Module.concat(parts)
  defp module(other), do: other
end
