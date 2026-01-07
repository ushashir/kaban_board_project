import Config

config :kanban_board, KanbanBoard.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "kanban_board_dev",
  stacktrace: true,
  show_sensitive_data_on_connection_error: true,
  pool_size: 10

config :kanban_board, KanbanBoardWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "VfZqfXARvY8GXb6c+ZOdgzg+XWAiX5+aSRX+BmOhOy/bf0CmSbbfa+tfHMFvz7jw",
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:default, ~w(--sourcemap=inline --watch)]},
    tailwind: {Tailwind, :install_and_run, [:default, ~w(--watch)]}
  ]

config :kanban_board, KanbanBoardWeb.Endpoint,
  live_reload: [
    patterns: [
      ~r"priv/static/.*(js|css|png|jpeg|jpg|gif|svg)$",
      ~r"priv/gettext/.*(po)$",
      ~r"lib/kanban_board_web/(controllers|live|components)/.*(ex|heex)$"
    ]
  ]

config :kanban_board, dev_routes: true

config :logger, :console, format: "[$level] $message\n"

config :phoenix, :stacktrace_depth, 20

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  debug_heex_annotations: true,
  enable_expensive_runtime_checks: true
