# R/mod_guard.R
guard_ui <- function(id) {
  ns <- NS(id)
  tagList(
    h3("Guard console"),
    p("Here will go scan / verify UI"),
    # example:
    # actionButton(ns("scan_btn"), "Scan asset"),
    # tableOutput(ns("scan_log"))
  )
}

guard_server <- function(id, auth) {
  moduleServer(id, function(input, output, session) {
    # you can use auth$user, auth$userData inside if needed
    # e.g. guard name, location, permissions
  })
}
