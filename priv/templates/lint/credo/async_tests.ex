defmodule SampleApp.Credo.AsyncTests do
  @moduledoc false

  use Credo.Check,
    id: "SA0001",
    category: :warning,
    base_priority: :high,
    explanations: [
      check: """
      Test modules must run in parallel.

      Pass `async: true` to every case template, including your own:

          use ExUnit.Case, async: true
          use MyApp.DataCase, async: true
      """
    ]

  @impl true
  def run(%SourceFile{} = source_file, params) do
    if String.ends_with?(source_file.filename, "_test.exs") do
      issue_meta = IssueMeta.for(source_file, params)
      Credo.Code.prewalk(source_file, &collect(&1, &2, issue_meta))
    else
      []
    end
  end

  defp collect({:use, meta, [{:__aliases__, _, parts} | opts]} = ast, issues, issue_meta) do
    name = parts |> List.last() |> to_string()

    if String.ends_with?(name, "Case") and not async?(opts) do
      issue =
        format_issue(issue_meta,
          message: "Test modules must pass `async: true`.",
          trigger: name,
          line_no: meta[:line]
        )

      {ast, [issue | issues]}
    else
      {ast, issues}
    end
  end

  defp collect(ast, issues, _issue_meta), do: {ast, issues}

  defp async?([opts]) when is_list(opts), do: opts[:async] == true
  defp async?(_opts), do: false
end
