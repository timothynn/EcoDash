library(shiny)
library(dplyr)
library(plotly)
library(readr)

# Load dataset
emissions <- read_csv("data/emissions.csv")

ui <- fluidPage(
    tags$link(rel = "stylesheet", type = "text/css", href = "style.css"),
  titlePanel("EcoDash: Global CO₂ Emissions Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("country", "Select Country:", 
                  choices = unique(emissions$country), 
                  selected = "Kenya"),
      sliderInput("year", "Select Year:", 
                  min = min(emissions$year), 
                  max = max(emissions$year),
                  value = max(emissions$year))
    ),
    
    mainPanel(
      plotlyOutput("trendPlot"),
      br(),
      dataTableOutput("summaryTable")
    )
  )
)

server <- function(input, output) {
  filtered_data <- reactive({
    emissions %>%
      filter(country == input$country & year <= input$year)
  })
  
  output$trendPlot <- renderPlotly({
    plot_ly(filtered_data(), 
            x = ~year, 
            y = ~co2, 
            type = 'scatter', 
            mode = 'lines+markers',
            line = list(color = 'forestgreen')) %>%
      layout(title = paste("CO₂ Emissions for", input$country),
             xaxis = list(title = "Year"),
             yaxis = list(title = "Emissions (MtCO₂)"))
  })
  
  output$summaryTable <- renderDataTable({
    filtered_data() %>%
      select(year, co2, population, gdp)
  })
}

shinyApp(ui, server)

