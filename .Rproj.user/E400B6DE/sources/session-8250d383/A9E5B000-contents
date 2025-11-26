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

base_ui <- fluidPage(
  titlePanel("Multi-user demo with SQLite + shinymanager (modular)"),
  verbatimTextOutput("auth_debug"),
  uiOutput("main_ui")
)

ui <- secure_app(
  ui = base_ui,
  enable_admin = TRUE   # gives built-in Admin mode button to admin users
)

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
