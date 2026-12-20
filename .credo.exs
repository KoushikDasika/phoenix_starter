%{
  configs: [
    %{
      name: "default",
      strict: true,
      files: %{
        included: [
          "lib/",
          "test/",
          "installer/lib/",
          "installer/test/",
          "priv/templates/lint/credo/"
        ],
        excluded: []
      },
      # `extra` adds to Credo's defaults. `enabled` would replace them.
      checks: %{extra: Enum.map(ExSlop.recommended_checks(), &{&1, []})}
    }
  ]
}
