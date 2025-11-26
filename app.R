# app.R ---------------------------------------------------------------
library(shiny)
library(shinymanager)
library(DBI)
library(RSQLite)

db_path    <- "credentials.sqlite"
passphrase <- "supersecret"

source("R/mod_guard.R")
source("R/mod_manager.R")
source("R/mod_admin.R")

# --------------------------------------------------------------------
# 1) Custom labels for the login page
# --------------------------------------------------------------------
shinymanager::set_labels(
  language      = "en",
  "please_auth" = "myAsset Secure Portal",
  "username"    = "Username",
  "password"    = "Password",
  "login"       = "Sign in",
  "logout"      = "Sign out",
  "admin_mode"  = "User admin",
  "go_to_app"   = "Enter dashboard"
)

# --------------------------------------------------------------------
# 2) Base UI (what you see AFTER login)
# --------------------------------------------------------------------
base_ui <- fluidPage(
  titlePanel("Multi-user demo with SQLite + shinymanager (modular)"),
  verbatimTextOutput("auth_debug"),
  uiOutput("main_ui")
)

# --------------------------------------------------------------------
# 3) Wrap base_ui in secure_app with customised login page
#     (styling is moved to www/login.css)
# --------------------------------------------------------------------
ui <- secure_app(
  ui = base_ui,
  enable_admin = TRUE,        # gives built-in Admin mode button to admin users
  language = "en",

  # Visual customisation for login screen:
  theme = "flatly",           # Bootswatch theme, change if you like
  background = NULL,          # let CSS handle the background

  # Content at the top of the login panel
  tags_top = tagList(
    # Load external CSS from www/login.css
    tags$head(
      tags$link(rel = "stylesheet", type = "text/css", href = "login.css")
    ),

    # Logo (place the file in www/myasset_logo.png)
    tags$img(
      src = "myasset_logo.png",
      height = 60,
      style = "display:block; margin:0 auto 10px auto;"
    ),

    tags$h2(
      "myAsset Verification Portal",
      class = "auth-title"
    ),
    tags$p(
      "Sign in with your assigned credentials to manage and verify assets.",
      class = "auth-subtitle"
    )
  ),

  # Content at the bottom of the login panel
  tags_bottom = tagList(
    tags$hr(),
    tags$p(
      "If you have trouble signing in, contact support@sigmoidanalytica.co.za",
      class = "auth-footer"
    ),
    tags$p(
      "© 2025 Sigmoid Analytica • Internal use only",
      class = "auth-footer"
    )
  )
)

# --------------------------------------------------------------------
# 4) Server
# --------------------------------------------------------------------
server <- function(input, output, session) {

  # 1) Authentication (no additional_columns in 1.0.410)
  res_auth <- secure_server(
    check_credentials = check_credentials(
      db         = db_path,
      passphrase = passphrase
    )
  )

  # 2) Debug: see what shinymanager returns
  output$auth_debug <- renderPrint({
    reactiveValuesToList(res_auth)
  })

  # 3) Role, read from userData$role
  role <- reactive({
    req(res_auth$result)
    tryCatch(res_auth$userData$role[1], error = function(e) NA_character_)
  })

  # 4) Route UI by role
  output$main_ui <- renderUI({
    r <- role()

    if (identical(r, "guard")) {
      guard_ui("guard")

    } else if (identical(r, "manager")) {
      manager_ui("manager")

    } else if (identical(r, "admin")) {
      admin_ui("admin")

    } else {
      tagList(
        h4(sprintf("Logged in as %s (role: %s)", res_auth$user, r)),
        p("No specific UI defined for this role yet.
          Check the 'role' column in credentials.sqlite.")
      )
    }
  })

  # 5) Attach module servers
  guard_server("guard",     auth = res_auth)
  manager_server("manager", auth = res_auth)
  admin_server("admin",     auth = res_auth,
               sqlite_path = db_path,
               passphrase  = passphrase)
}

shinyApp(ui, server)
