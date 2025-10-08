# Log File Parser
# This script parses log files and extracts relevant information

library(tidyverse)
library(lubridate)
library(stringr)

#' Parse log file and convert to data frame
#' @param log_file_path Path to the log file
#' @return A data frame with parsed log entries
parse_log_file <- function(log_file_path) {

  # Read the log file
  log_lines <- readLines(log_file_path)

  # Initialize empty lists to store parsed data
  timestamps <- c()
  log_levels <- c()
  messages <- c()
  ip_addresses <- c()

  # Regular expression patterns
  timestamp_pattern <- "\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2}"
  level_pattern <- "\\[(INFO|WARNING|ERROR|DEBUG|CRITICAL)\\]"
  ip_pattern <- "\\b(?:\\d{1,3}\\.){3}\\d{1,3}\\b"

  # Parse each line
  for (line in log_lines) {
    # Extract timestamp
    timestamp <- str_extract(line, timestamp_pattern)
    timestamps <- c(timestamps, ifelse(is.na(timestamp), NA, timestamp))

    # Extract log level
    level <- str_extract(line, level_pattern)
    level <- str_replace_all(level, "\\[|\\]", "")
    log_levels <- c(log_levels, ifelse(is.na(level), "INFO", level))

    # Extract IP address if present
    ip <- str_extract(line, ip_pattern)
    ip_addresses <- c(ip_addresses, ifelse(is.na(ip), NA, ip))

    # Extract message (everything after the log level)
    message <- str_replace(line, paste0("^.*", level_pattern, "\\s*"), "")
    messages <- c(messages, message)
  }

  # Create data frame
  log_df <- data.frame(
    timestamp = ymd_hms(timestamps, quiet = TRUE),
    level = log_levels,
    ip_address = ip_addresses,
    message = messages,
    stringsAsFactors = FALSE
  )

  # Add additional features
  log_df <- log_df %>%
    mutate(
      hour = hour(timestamp),
      day_of_week = wday(timestamp, label = TRUE),
      date = as.Date(timestamp),
      message_length = nchar(message)
    )

  return(log_df)
}

#' Calculate log statistics
#' @param log_df Parsed log data frame
#' @return Summary statistics
get_log_stats <- function(log_df) {
  stats <- list(
    total_entries = nrow(log_df),
    date_range = range(log_df$timestamp, na.rm = TRUE),
    level_counts = table(log_df$level),
    unique_ips = length(unique(log_df$ip_address[!is.na(log_df$ip_address)])),
    error_rate = sum(log_df$level %in% c("ERROR", "CRITICAL")) / nrow(log_df)
  )

  return(stats)
}

#' Main execution
if (!interactive()) {
  # Example usage
  log_file <- "../data/sample_log.txt"
  parsed_logs <- parse_log_file(log_file)

  # Save parsed data
  saveRDS(parsed_logs, "../output/parsed_logs.rds")
  write.csv(parsed_logs, "../output/parsed_logs.csv", row.names = FALSE)

  # Print statistics
  stats <- get_log_stats(parsed_logs)
  print(stats)
}
