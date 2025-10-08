# Anomaly Detection Script
# This script detects anomalies in log data using multiple techniques

library(tidyverse)
library(lubridate)
library(anomalize)

#' Detect time-based anomalies using statistical methods
#' @param log_df Parsed log data frame
#' @return Data frame with anomaly flags
detect_time_anomalies <- function(log_df) {

  # Count log entries per hour
  hourly_counts <- log_df %>%
    mutate(timestamp_hour = floor_date(timestamp, "hour")) %>%
    group_by(timestamp_hour) %>%
    summarise(count = n(), .groups = "drop")

  # Detect anomalies using IQR method
  Q1 <- quantile(hourly_counts$count, 0.25, na.rm = TRUE)
  Q3 <- quantile(hourly_counts$count, 0.75, na.rm = TRUE)
  IQR_value <- Q3 - Q1

  hourly_counts <- hourly_counts %>%
    mutate(
      is_anomaly = count < (Q1 - 1.5 * IQR_value) | count > (Q3 + 1.5 * IQR_value),
      anomaly_type = case_when(
        count < (Q1 - 1.5 * IQR_value) ~ "Low Activity",
        count > (Q3 + 1.5 * IQR_value) ~ "High Activity",
        TRUE ~ "Normal"
      )
    )

  return(hourly_counts)
}

#' Detect error rate anomalies
#' @param log_df Parsed log data frame
#' @return Data frame with error rate anomalies
detect_error_anomalies <- function(log_df) {

  # Calculate error rate per hour
  error_rates <- log_df %>%
    mutate(timestamp_hour = floor_date(timestamp, "hour")) %>%
    group_by(timestamp_hour) %>%
    summarise(
      total_logs = n(),
      error_count = sum(level %in% c("ERROR", "CRITICAL")),
      error_rate = error_count / total_logs,
      .groups = "drop"
    )

  # Detect anomalies using z-score
  mean_error_rate <- mean(error_rates$error_rate, na.rm = TRUE)
  sd_error_rate <- sd(error_rates$error_rate, na.rm = TRUE)

  error_rates <- error_rates %>%
    mutate(
      z_score = (error_rate - mean_error_rate) / sd_error_rate,
      is_anomaly = abs(z_score) > 2,  # 2 standard deviations
      severity = case_when(
        z_score > 3 ~ "Critical",
        z_score > 2 ~ "High",
        z_score < -2 ~ "Unusually Low",
        TRUE ~ "Normal"
      )
    )

  return(error_rates)
}

#' Detect IP-based anomalies
#' @param log_df Parsed log data frame
#' @return Data frame with suspicious IP addresses
detect_ip_anomalies <- function(log_df) {

  # Analyze IP request patterns
  ip_stats <- log_df %>%
    filter(!is.na(ip_address)) %>%
    group_by(ip_address) %>%
    summarise(
      request_count = n(),
      error_count = sum(level %in% c("ERROR", "CRITICAL")),
      error_rate = error_count / request_count,
      unique_hours = n_distinct(floor_date(timestamp, "hour")),
      .groups = "drop"
    )

  # Calculate thresholds
  mean_requests <- mean(ip_stats$request_count)
  sd_requests <- sd(ip_stats$request_count)

  ip_stats <- ip_stats %>%
    mutate(
      is_suspicious = request_count > (mean_requests + 2 * sd_requests) |
                      error_rate > 0.5,
      suspicion_reason = case_when(
        request_count > (mean_requests + 2 * sd_requests) & error_rate > 0.5 ~
          "High request rate with high errors",
        request_count > (mean_requests + 2 * sd_requests) ~
          "Unusually high request rate",
        error_rate > 0.5 ~
          "High error rate",
        TRUE ~ "Normal"
      )
    ) %>%
    arrange(desc(is_suspicious), desc(request_count))

  return(ip_stats)
}

#' Detect message pattern anomalies
#' @param log_df Parsed log data frame
#' @return Data frame with unusual message patterns
detect_message_anomalies <- function(log_df) {

  # Look for repeated error messages
  message_patterns <- log_df %>%
    filter(level %in% c("ERROR", "CRITICAL")) %>%
    group_by(message) %>%
    summarise(
      occurrence_count = n(),
      first_seen = min(timestamp),
      last_seen = max(timestamp),
      .groups = "drop"
    ) %>%
    arrange(desc(occurrence_count))

  # Flag patterns that repeat excessively
  threshold <- quantile(message_patterns$occurrence_count, 0.9)

  message_patterns <- message_patterns %>%
    mutate(
      is_anomaly = occurrence_count > threshold,
      pattern_type = case_when(
        occurrence_count > threshold ~ "Repeated Error Pattern",
        TRUE ~ "Normal"
      )
    )

  return(message_patterns)
}

#' Generate comprehensive anomaly report
#' @param log_df Parsed log data frame
#' @return List containing all anomaly detection results
generate_anomaly_report <- function(log_df) {

  report <- list(
    time_anomalies = detect_time_anomalies(log_df),
    error_anomalies = detect_error_anomalies(log_df),
    ip_anomalies = detect_ip_anomalies(log_df),
    message_anomalies = detect_message_anomalies(log_df)
  )

  # Summary statistics
  report$summary <- list(
    total_time_anomalies = sum(report$time_anomalies$is_anomaly),
    total_error_anomalies = sum(report$error_anomalies$is_anomaly),
    total_suspicious_ips = sum(report$ip_anomalies$is_suspicious),
    total_message_patterns = sum(report$message_anomalies$is_anomaly)
  )

  return(report)
}

#' Main execution
if (!interactive()) {
  # Load parsed log data
  log_df <- readRDS("../output/parsed_logs.rds")

  # Generate anomaly report
  anomaly_report <- generate_anomaly_report(log_df)

  # Save results
  saveRDS(anomaly_report, "../output/anomaly_report.rds")

  # Save individual components as CSV
  write.csv(anomaly_report$time_anomalies,
            "../output/time_anomalies.csv", row.names = FALSE)
  write.csv(anomaly_report$error_anomalies,
            "../output/error_anomalies.csv", row.names = FALSE)
  write.csv(anomaly_report$ip_anomalies,
            "../output/ip_anomalies.csv", row.names = FALSE)
  write.csv(anomaly_report$message_anomalies,
            "../output/message_anomalies.csv", row.names = FALSE)

  # Print summary
  cat("\n=== Anomaly Detection Summary ===\n")
  print(anomaly_report$summary)
}
