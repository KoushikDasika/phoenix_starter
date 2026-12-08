# Strict Credo configuration. No baselines, no suppression directives, and no
# application-specific exclusions: the gates must stay honest as the app grows.
# Custom project checks live in credo/ and are appended once they exist.
%{
  configs: [
    %{
      name: "default",
      strict: true,
      color: true,
      files: %{
        included: [
          "lib/",
          "test/",
          "credo/",
          "priv/repo/migrations/"
        ],
        excluded: [
          ~r"/_build/",
          ~r"/deps/",
          ~r"/node_modules/",
          ~r"/priv/static/"
        ]
      },
      checks: %{
        # ExSlop recommended set, appended to the explicit list so strict mode
        # stays reproducible instead of relying on plugin auto-enable.
        enabled:
          Enum.map(ExSlop.recommended_checks(), &{&1, []}) ++
            [
              {PhoenixStarter.Credo.Tests.NoApplicationPutEnvInTests, []},
              {PhoenixStarter.Credo.Tests.NoGlobalStateInTests, []},
              {PhoenixStarter.Credo.Design.RawSpawnCheck, []},
              {PhoenixStarter.Credo.Design.TestAsyncCheck, []}
            ]
      }
    }
  ]
}
