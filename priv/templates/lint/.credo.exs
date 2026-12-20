%{
  configs: [
    %{
      name: "default",
      strict: true,
      requires: ["./credo/*.ex"],
      files: %{
        included: ["lib/", "test/", "credo/", "priv/repo/"],
        excluded: []
      },
      checks: %{
        # `extra` adds to Credo's defaults. `enabled` would replace them.
        extra:
          Enum.map(ExSlop.recommended_checks(), &{&1, []}) ++
            [
              {LexCredo.Check.Warning.NamedOtpBuiltins, []},
              {LexCredo.Check.Warning.NoComplexWithElse, []},
              {LexCredo.Check.Warning.NoEnumAllAssert, []},
              {LexCredo.Check.Warning.NoProcessSleepInTests, []},
              {LexCredo.Check.Warning.NonBooleanWithStrictOperator, []},
              {LexCredo.Check.Warning.UseStartSupervised, []},
              {SampleApp.Credo.AsyncTests, []},
              {SampleApp.Credo.NoGlobalStateInTests, []},
              {SampleApp.Credo.NoUnsupervisedProcesses, []}
            ]
      }
    }
  ]
}
