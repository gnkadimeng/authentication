library(shinymanager)

# Path for the SQLite DB (relative to app directory)
db_path <- "credentials.sqlite"

# Define initial users (add whatever columns you need)
credentials <- data.frame(
  user     = c("admin",  "guard1",  "manager1"),
  password = c("adminpw","guardpw", "managerpw"),
  admin    = c(TRUE,     FALSE,     FALSE),   # can use shinymanager admin interface
  role     = c("admin",  "guard",   "manager"),
  stringsAsFactors = FALSE
)

# Create the SQLite DB
create_db(
  credentials_data = credentials,
  sqlite_path      = db_path,
  passphrase       = "supersecret",  # encrypts passwords (set your own)
  # you can add `salt` etc. if you like, but defaults are fine
)

cat("SQLite credentials DB created at:", db_path, "\n")
