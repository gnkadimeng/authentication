# R/mod_manager.R

# =========================
# Manager Module - UI
# =========================
manager_ui <- function(id) {
  ns <- NS(id)

  tagList(
    h3("Manager dashboard"),

    # High-level info about who's logged in
    uiOutput(ns("manager_header")),

    hr(),

    # Filters
    fluidRow(
      column(
        width = 4,
        selectInput(
          ns("location_filter"),
          "Location",
          choices = c("All locations",
                      "Johannesburg - Main Office",
                      "Pretoria - Branch Office",
                      "Cape Town - Regional Office",
                      "Durban - Warehouse",
                      "Polokwane - District Office",
                      "Bloemfontein - Regional Office"),
          selected = "All locations"
        )
      ),
      column(
        width = 4,
        checkboxInput(
          ns("show_exceptions_only"),
          "Show exceptions only (e.g. not verified / discrepancies)",
          value = FALSE
        )
      )
    ),

    hr(),

    # KPI summary row
    fluidRow(
      column(
        width = 3,
        wellPanel(
          h4("Total assets"),
          strong(textOutput(ns("kpi_total_assets")))
        )
      ),
      column(
        width = 3,
        wellPanel(
          h4("Verified"),
          strong(textOutput(ns("kpi_verified_assets")))
        )
      ),
      column(
        width = 3,
        wellPanel(
          h4("Pending"),
          strong(textOutput(ns("kpi_pending_assets")))
        )
      ),
      column(
        width = 3,
        wellPanel(
          h4("Exceptions"),
          strong(textOutput(ns("kpi_exception_assets")))
        )
      )
    ),

    hr(),

    # Detailed table
    h4("Verification details"),
    tableOutput(ns("manager_table"))
  )
}

# =========================
# Manager Module - Server
# =========================
manager_server <- function(id, auth) {
  moduleServer(id, function(input, output, session) {

    ns <- session$ns

    # -------------------------
    # Header / context
    # -------------------------
    output$manager_header <- renderUI({
      req(auth$result)

      role <- tryCatch(auth$userData$role[1], error = function(e) NA_character_)

      tagList(
        strong(sprintf("Logged in as: %s (%s)", auth$user, role)),
        br(),
        span("Manager view: high-level overview of asset verification status.")
      )
    })

    # -------------------------
    # Example data (placeholder)
    # Replace this with your real assets/verification table later
    # -------------------------
    base_data <- reactive({
      set.seed(123)  # for reproducibility

      n <- 200

      locations <- c(
        "Johannesburg - Main Office",
        "Pretoria - Branch Office",
        "Cape Town - Regional Office",
        "Durban - Warehouse",
        "Polokwane - District Office",
        "Bloemfontein - Regional Office"
      )

      status <- c("Verified", "Pending", "Exception")

      data.frame(
        asset_id     = sprintf("A-%05d", 1:n),
        description  = paste("Asset", 1:n),
        location     = sample(locations, n, replace = TRUE),
        status       = sample(status, n, replace = TRUE, prob = c(0.6, 0.3, 0.1)),
        verified_by  = sample(c("guard1", "guard2", "guard3"), n, replace = TRUE),
        verified_at  = Sys.Date() - sample(0:30, n, replace = TRUE),
        stringsAsFactors = FALSE
      )
    })

    # -------------------------
    # Apply filters
    # -------------------------
    filtered_data <- reactive({
      req(base_data())

      df <- base_data()

      # location filter
      if (!is.null(input$location_filter) &&
          input$location_filter != "All locations") {
        df <- df[df$location == input$location_filter, , drop = FALSE]
      }

      # exceptions only
      if (isTRUE(input$show_exceptions_only)) {
        df <- df[df$status == "Exception", , drop = FALSE]
      }

      df
    })

    # -------------------------
    # KPIs
    # -------------------------
    output$kpi_total_assets <- renderText({
      nrow(filtered_data())
    })

    output$kpi_verified_assets <- renderText({
      sum(filtered_data()$status == "Verified")
    })

    output$kpi_pending_assets <- renderText({
      sum(filtered_data()$status == "Pending")
    })

    output$kpi_exception_assets <- renderText({
      sum(filtered_data()$status == "Exception")
    })

    # -------------------------
    # Table
    # -------------------------
    output$manager_table <- renderTable({
      head(filtered_data(), 50)  # show first 50 rows as a simple table
    })
  })
}
