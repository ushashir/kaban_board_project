alias KanbanBoard.Repo
alias KanbanBoard.Accounts.User
alias KanbanBoard.Boards.{Board, Column, Card, Label}

# Clear existing data
Repo.delete_all(Card)
Repo.delete_all(Column)
Repo.delete_all(Label)
Repo.delete_all(Board)
Repo.delete_all(User)

# Create demo user
{:ok, user} =
  %User{}
  |> User.registration_changeset(%{
    email: "demo@example.com",
    password: "password123",
    name: "Demo User"
  })
  |> Repo.insert()

IO.puts("Created demo user: demo@example.com / password123")

# Create a sample board
{:ok, board} =
  %Board{}
  |> Board.changeset(%{
    title: "Project Alpha",
    description: "Main project board",
    user_id: user.id,
    background_color: "#3b82f6"
  })
  |> Repo.insert()

# Create columns
{:ok, todo_col} =
  %Column{}
  |> Column.changeset(%{
    title: "To Do",
    position: 0,
    board_id: board.id
  })
  |> Repo.insert()

{:ok, in_progress_col} =
  %Column{}
  |> Column.changeset(%{
    title: "In Progress",
    position: 1,
    board_id: board.id
  })
  |> Repo.insert()

{:ok, done_col} =
  %Column{}
  |> Column.changeset(%{
    title: "Done",
    position: 2,
    board_id: board.id
  })
  |> Repo.insert()

# Create labels
{:ok, bug_label} =
  %Label{}
  |> Label.changeset(%{
    name: "Bug",
    color: "#ef4444",
    board_id: board.id
  })
  |> Repo.insert()

{:ok, feature_label} =
  %Label{}
  |> Label.changeset(%{
    name: "Feature",
    color: "#10b981",
    board_id: board.id
  })
  |> Repo.insert()

{:ok, urgent_label} =
  %Label{}
  |> Label.changeset(%{
    name: "Urgent",
    color: "#f59e0b",
    board_id: board.id
  })
  |> Repo.insert()

# Create sample cards
%Card{}
|> Card.changeset(%{
  title: "Setup project repository",
  description: "Initialize git repo and setup CI/CD pipeline",
  position: 0,
  column_id: done_col.id,
  creator_id: user.id
})
|> Repo.insert()

%Card{}
|> Card.changeset(%{
  title: "Design database schema",
  description: "Create ER diagrams and migration files",
  position: 0,
  column_id: in_progress_col.id,
  creator_id: user.id
})
|> Repo.insert()

%Card{}
|> Card.changeset(%{
  title: "Implement user authentication",
  description: "Add login, registration, and password reset",
  position: 0,
  column_id: todo_col.id,
  creator_id: user.id
})
|> Repo.insert()

%Card{}
|> Card.changeset(%{
  title: "Create API documentation",
  description: "Document all REST API endpoints",
  position: 1,
  column_id: todo_col.id,
  creator_id: user.id
})
|> Repo.insert()

%Card{}
|> Card.changeset(%{
  title: "Fix login bug",
  description: "Users can't login with special characters in password",
  position: 2,
  column_id: todo_col.id,
  creator_id: user.id
})
|> Repo.insert()

IO.puts("Created sample board with columns and cards")
IO.puts("Run: mix phx.server")
IO.puts("Visit: http://localhost:4000")
