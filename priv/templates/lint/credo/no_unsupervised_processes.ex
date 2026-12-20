defmodule SampleApp.Credo.NoUnsupervisedProcesses do
  @moduledoc false

  use Credo.Check,
    id: "SA0003",
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Processes must run under a supervisor.

      A bare `spawn` or `Task.start` is not restarted when it crashes or stopped
      when the app shuts down. Use `Task.Supervisor`, `DynamicSupervisor`, or a
      child in your supervision tree.
      """
    ]

  @spawns [:spawn, :spawn_link, :spawn_monitor]
  @definitions [:def, :defp, :defmacro, :defmacrop]

  @impl true
  def run(%SourceFile{} = source_file, params) do
    issue_meta = IssueMeta.for(source_file, params)
    Credo.Code.prewalk(source_file, &collect(&1, &2, issue_meta))
  end

  # Skip the function head, so that defining a `spawn` function is not a call to it.
  defp collect({kind, meta, [_head | body]}, issues, _issue_meta) when kind in @definitions do
    {{kind, meta, body}, issues}
  end

  defp collect({fun, meta, args} = ast, issues, issue_meta)
       when fun in @spawns and is_list(args) do
    {ast, [issue(issue_meta, meta, to_string(fun)) | issues]}
  end

  defp collect({{:., meta, [target, fun]}, _, _} = ast, issues, issue_meta) do
    case {target, fun} do
      {{:__aliases__, _, [:Task]}, :start} ->
        {ast, [issue(issue_meta, meta, "Task.start") | issues]}

      {{:__aliases__, _, [:Kernel]}, fun} when fun in @spawns ->
        {ast, [issue(issue_meta, meta, "Kernel.#{fun}") | issues]}

      _other ->
        {ast, issues}
    end
  end

  defp collect(ast, issues, _issue_meta), do: {ast, issues}

  defp issue(issue_meta, meta, call) do
    format_issue(issue_meta,
      message: "#{call} starts a process outside the supervision tree.",
      trigger: call,
      line_no: meta[:line]
    )
  end
end
