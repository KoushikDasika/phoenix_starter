[
  import_deps: [:igniter],
  inputs: [
    "{mix,.formatter,.credo}.exs",
    "{lib,test}/**/*.{ex,exs}",
    "installer/mix.exs",
    "installer/lib/**/*.ex",
    "priv/templates/lint/credo/*.ex"
  ]
]
