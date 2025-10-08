# Visualization Script for Log Analysis and Anomaly Detection
# This script creates comprehensive visualizations of log data and anomalies

library(tidyverse)
library(lubridate)
library(scales)
library(gridExtra)
library(RColorBrewer)

#' Create time series plot of log activity
#' @param log_df Parsed log data frame
#' @return ggplot object
plot_log_timeline <- function(log_df) {

  hourly_data <- log_df %>%
    mutate(timestamp_hour = floor_date(timestamp, "hour")) %>%
    group_by(timestamp_hour, level) %>%
    summarise(count = n(), .groups = "drop")

  p <- ggplot(hourly_data, aes(x = timestamp_hour, y = count, fill = level)) +
    geom_area(alpha = 0.7) +
    scale_fill_manual(values = c(
      "INFO" = "#2ecc71",
      "WARNING" = "#f39c12",
      "ERROR" = "#e74c3c",
      "CRITICAL" = "#c0392b",
      "DEBUG" = "#3498db"
    )) +
    labs(
      title = "Log Activity Timeline",
      subtitle = "Distribution of log levels over time",
      x = "Time",
      y = "Number of Log Entries",
      fill = "Log Level"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14),
      legend.position = "bottom"
    )

  return(p)
}

#' Create log level distribution pie chart
#' @param log_df Parsed log data frame
#' @return ggplot object
plot_level_distribution <- function(log_df) {

  level_counts <- log_df %>%
    group_by(level) %>%
    summarise(count = n(), .groups = "drop") %>%
    mutate(percentage = count / sum(count) * 100)

  p <- ggplot(level_counts, aes(x = "", y = count, fill = level)) +
    geom_bar(stat = "identity", width = 1) +
    coord_polar("y", start = 0) +
    scale_fill_manual(values = c(
      "INFO" = "#2ecc71",
      "WARNING" = "#f39c12",
      "ERROR" = "#e74c3c",
      "CRITICAL" = "#c0392b",
      "DEBUG" = "#3498db"
    )) +
    geom_text(aes(label = paste0(round(percentage, 1), "%")),
              position = position_stack(vjust = 0.5)) +
    labs(
      title = "Log Level Distribution",
      fill = "Log Level"
    ) +
    theme_void() +
    theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5))

  return(p)
}

#' Plot time-based anomalies
#' @param time_anomalies Time anomaly data frame
#' @return ggplot object
plot_time_anomalies <- function(time_anomalies) {

  p <- ggplot(time_anomalies, aes(x = timestamp_hour, y = count)) +
    geom_line(color = "#3498db", size = 1) +
    geom_point(data = filter(time_anomalies, is_anomaly),
               aes(color = anomaly_type), size = 3) +
    scale_color_manual(values = c(
      "High Activity" = "#e74c3c",
      "Low Activity" = "#f39c12"
    )) +
    labs(
      title = "Time-Based Anomaly Detection",
      subtitle = "Anomalous log activity patterns",
      x = "Time",
      y = "Log Count per Hour",
      color = "Anomaly Type"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14),
      legend.position = "bottom"
    )

  return(p)
}

#' Plot error rate anomalies
#' @param error_anomalies Error anomaly data frame
#' @return ggplot object
plot_error_anomalies <- function(error_anomalies) {

  p <- ggplot(error_anomalies, aes(x = timestamp_hour, y = error_rate * 100)) +
    geom_line(color = "#2ecc71", size = 1) +
    geom_point(data = filter(error_anomalies, is_anomaly),
               aes(color = severity), size = 3) +
    scale_color_manual(values = c(
      "Critical" = "#c0392b",
      "High" = "#e74c3c",
      "Unusually Low" = "#3498db"
    )) +
    labs(
      title = "Error Rate Anomaly Detection",
      subtitle = "Unusual error rate patterns",
      x = "Time",
      y = "Error Rate (%)",
      color = "Severity"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14),
      legend.position = "bottom"
    )

  return(p)
}

#' Plot top suspicious IP addresses
#' @param ip_anomalies IP anomaly data frame
#' @return ggplot object
plot_suspicious_ips <- function(ip_anomalies) {

  top_ips <- ip_anomalies %>%
    filter(is_suspicious) %>%
    head(10)

  if (nrow(top_ips) == 0) {
    # Create empty plot with message
    p <- ggplot() +
      annotate("text", x = 1, y = 1, label = "No suspicious IPs detected", size = 6) +
      theme_void()
    return(p)
  }

  p <- ggplot(top_ips, aes(x = reorder(ip_address, request_count),
                           y = request_count, fill = error_rate)) +
    geom_bar(stat = "identity") +
    coord_flip() +
    scale_fill_gradient(low = "#f39c12", high = "#c0392b",
                        labels = percent) +
    labs(
      title = "Top Suspicious IP Addresses",
      subtitle = "IPs with unusual request patterns",
      x = "IP Address",
      y = "Request Count",
      fill = "Error Rate"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14),
      legend.position = "bottom"
    )

  return(p)
}

#' Plot hourly activity heatmap
#' @param log_df Parsed log data frame
#' @return ggplot object
plot_activity_heatmap <- function(log_df) {

  heatmap_data <- log_df %>%
    mutate(
      hour = hour(timestamp),
      day = as.Date(timestamp)
    ) %>%
    group_by(day, hour) %>%
    summarise(count = n(), .groups = "drop")

  p <- ggplot(heatmap_data, aes(x = hour, y = day, fill = count)) +
    geom_tile(color = "white") +
    scale_fill_gradient(low = "#ecf0f1", high = "#e74c3c") +
    scale_x_continuous(breaks = seq(0, 23, 2)) +
    labs(
      title = "Activity Heatmap",
      subtitle = "Log activity by hour and day",
      x = "Hour of Day",
      y = "Date",
      fill = "Log Count"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14),
      legend.position = "right"
    )

  return(p)
}

#' Plot top error messages
#' @param message_anomalies Message anomaly data frame
#' @return ggplot object
plot_error_messages <- function(message_anomalies) {

  top_errors <- message_anomalies %>%
    filter(is_anomaly) %>%
    head(10) %>%
    mutate(message_short = str_trunc(message, 50))

  if (nrow(top_errors) == 0) {
    # Create empty plot with message
    p <- ggplot() +
      annotate("text", x = 1, y = 1, label = "No repeated error patterns detected", size = 6) +
      theme_void()
    return(p)
  }

  p <- ggplot(top_errors, aes(x = reorder(message_short, occurrence_count),
                              y = occurrence_count)) +
    geom_bar(stat = "identity", fill = "#e74c3c") +
    coord_flip() +
    labs(
      title = "Repeated Error Patterns",
      subtitle = "Most frequently occurring error messages",
      x = "Error Message",
      y = "Occurrence Count"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold", size = 14)
    )

  return(p)
}

#' Generate all visualizations and save them
#' @param log_df Parsed log data frame
#' @param anomaly_report Anomaly detection report
#' @param output_dir Directory to save plots
generate_all_plots <- function(log_df, anomaly_report, output_dir = "../plots") {

  # Create individual plots
  p1 <- plot_log_timeline(log_df)
  ggsave(file.path(output_dir, "01_timeline.png"), p1,
         width = 12, height = 6, dpi = 300)

  p2 <- plot_level_distribution(log_df)
  ggsave(file.path(output_dir, "02_level_distribution.png"), p2,
         width = 8, height = 6, dpi = 300)

  p3 <- plot_time_anomalies(anomaly_report$time_anomalies)
  ggsave(file.path(output_dir, "03_time_anomalies.png"), p3,
         width = 12, height = 6, dpi = 300)

  p4 <- plot_error_anomalies(anomaly_report$error_anomalies)
  ggsave(file.path(output_dir, "04_error_anomalies.png"), p4,
         width = 12, height = 6, dpi = 300)

  p5 <- plot_suspicious_ips(anomaly_report$ip_anomalies)
  ggsave(file.path(output_dir, "05_suspicious_ips.png"), p5,
         width = 10, height = 6, dpi = 300)

  p6 <- plot_activity_heatmap(log_df)
  ggsave(file.path(output_dir, "06_activity_heatmap.png"), p6,
         width = 12, height = 6, dpi = 300)

  p7 <- plot_error_messages(anomaly_report$message_anomalies)
  ggsave(file.path(output_dir, "07_error_patterns.png"), p7,
         width = 10, height = 6, dpi = 300)

  # Create dashboard with multiple plots
  dashboard <- grid.arrange(p2, p5, p7, ncol = 2)
  ggsave(file.path(output_dir, "00_dashboard.png"), dashboard,
         width = 16, height = 12, dpi = 300)

  cat("All visualizations saved to:", output_dir, "\n")
}

#' Main execution
if (!interactive()) {
  # Load data
  log_df <- readRDS("../output/parsed_logs.rds")
  anomaly_report <- readRDS("../output/anomaly_report.rds")

  # Generate and save all plots
  generate_all_plots(log_df, anomaly_report)

  cat("\nVisualization generation completed successfully!\n")
}
