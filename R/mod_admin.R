# R/mod_admin.R

# =========================
# Admin Module - UI
# =========================
admin_ui <- function(id) {
  ns <- NS(id)

  tagList(
    h3("Admin dashboard"),

    # who is logged in, what role
    uiOutput(ns("admin_header")),

    hr(),

    tabsetPanel(
      id = ns("admin_tabs"),

      # ---- Tab 1: System overview ----
      tabPanel(
        "System overview",
        br(),
        fluidRow(
          column(
            width = 3,
            wellPanel(
              h4("Total users"),
              strong(textOutput(ns("kpi_total_users")))
            )
          ),
          column(
            width = 3,
            wellPanel(
              h4("Guards"),
              strong(textOutput(ns("kpi_total_guards")))
            )
          ),
          column(
            width = 3,
            wellPanel(
              h4("Managers"),
              strong(textOutput(ns("kpi_total_managers")))
            )
          ),
          column(
            width = 3,
            wellPanel(
              h4("Admins"),
              strong(textOutput(ns("kpi_total_admins")))
            )
          )
        ),
        hr(),
        h4("Notes"),
        p("This is your own admin dashboard (KPIs, system health, etc.)."),
        p("To manage users (create / edit / delete), use the built-in ",
          strong("shinymanager Admin mode"),
          " button that appears for admin users.")
      )

      # You can add more tabs here later (e.g. logs, config switches, etc.)
    )
  )
}

# =========================
# Admin Module - Server
# =========================
# We only read from the credentials SQLite, we DO NOT call shinymanager::admin_server.
admin_server <- function(id, auth, sqlite_path, passphrase) {
  moduleServer(id, function(input, output, session) {

    ns <- session$ns

    # -------------------------
    # Header / context
    # -------------------------
    output$admin_header <- renderUI({
      req(auth$result)

      role <- tryCatch(auth$userData$role[1], error = function(e) NA_character_)

      tagList(
        strong(sprintf("Logged in as: %s (%s)", auth$user, role)),
        br(),
        span("Admin dashboard: system overview.")
      )
    })

    # -------------------------
    # Read credentials table from SQLite for KPIs
    # -------------------------
    creds_reactive <- reactive({
      conn <- DBI::dbConnect(RSQLite::SQLite(), dbname = sqlite_path)
      on.exit(DBI::dbDisconnect(conn), add = TRUE)

      # shinymanager stores users in table "credentials", encrypted
      shinymanager::read_db_decrypt(
        conn      = conn,
        name      = "credentials",
        passphrase = passphrase
      )
    })

    output$kpi_total_users <- renderText({
      nrow(creds_reactive())
    })

    output$kpi_total_guards <- renderText({
      sum(creds_reactive()$role == "guard", na.rm = TRUE)
    })

    output$kpi_total_managers <- renderText({
      sum(creds_reactive()$role == "manager", na.rm = TRUE)
    })

    output$kpi_total_admins <- renderText({
      # shinymanager uses logical column `admin` to flag admins
      sum(creds_reactive()$admin %in% TRUE, na.rm = TRUE)
    })
  })
}
