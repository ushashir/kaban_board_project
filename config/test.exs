import Config

config :kanban_board, KanbanBoard.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "kanban_board_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10

config :kanban_board, KanbanBoardWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "SECRET_KEY_BASE_FOR_TEST",
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime
