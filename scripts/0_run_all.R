# Complete Pipeline Script
# Run this script to execute the entire log analysis workflow

cat("=======================================================\n")
cat("  Log File Analysis and Anomaly Detection Pipeline    \n")
cat("=======================================================\n\n")

# Set working directory to scripts folder if not already there
if (basename(getwd()) != "scripts") {
  if (dir.exists("scripts")) {
    setwd("scripts")
  }
}

# Install required packages if not already installed
cat("Checking required packages...\n")
required_packages <- c(
  "tidyverse",
  "lubridate",
  "stringr",
  "scales",
  "gridExtra",
  "RColorBrewer"
)

for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    cat("Installing package:", pkg, "\n")
    install.packages(pkg, repos = "http://cran.us.r-project.org")
    library(pkg, character.only = TRUE)
  }
}

cat("\nAll required packages loaded successfully!\n\n")

# Step 1: Parse Log File
cat("=======================================================\n")
cat("STEP 1: Parsing Log File\n")
cat("=======================================================\n")
source("1_log_parser.R")

log_file_path <- "../data/sample_log.txt"
if (!file.exists(log_file_path)) {
  stop("Log file not found at: ", log_file_path)
}

cat("Parsing log file:", log_file_path, "\n")
log_df <- parse_log_file(log_file_path)
cat("Successfully parsed", nrow(log_df), "log entries\n\n")

# Display log statistics
stats <- get_log_stats(log_df)
cat("Log Statistics:\n")
cat("- Total Entries:", stats$total_entries, "\n")
cat("- Date Range:", format(stats$date_range[1]), "to", format(stats$date_range[2]), "\n")
cat("- Unique IPs:", stats$unique_ips, "\n")
cat("- Error Rate:", sprintf("%.2f%%", stats$error_rate * 100), "\n")
cat("\nLog Level Distribution:\n")
print(stats$level_counts)

# Save parsed data
saveRDS(log_df, "../output/parsed_logs.rds")
write.csv(log_df, "../output/parsed_logs.csv", row.names = FALSE)
cat("\nParsed data saved to output folder\n\n")

# Step 2: Anomaly Detection
cat("=======================================================\n")
cat("STEP 2: Detecting Anomalies\n")
cat("=======================================================\n")
source("2_anomaly_detection.R")

cat("Running anomaly detection algorithms...\n")
anomaly_report <- generate_anomaly_report(log_df)

cat("\nAnomaly Detection Summary:\n")
cat("- Time-based anomalies:", anomaly_report$summary$total_time_anomalies, "\n")
cat("- Error rate anomalies:", anomaly_report$summary$total_error_anomalies, "\n")
cat("- Suspicious IPs:", anomaly_report$summary$total_suspicious_ips, "\n")
cat("- Repeated error patterns:", anomaly_report$summary$total_message_patterns, "\n")

# Save anomaly results
saveRDS(anomaly_report, "../output/anomaly_report.rds")
write.csv(anomaly_report$time_anomalies, "../output/time_anomalies.csv", row.names = FALSE)
write.csv(anomaly_report$error_anomalies, "../output/error_anomalies.csv", row.names = FALSE)
write.csv(anomaly_report$ip_anomalies, "../output/ip_anomalies.csv", row.names = FALSE)
write.csv(anomaly_report$message_anomalies, "../output/message_anomalies.csv", row.names = FALSE)
cat("\nAnomaly reports saved to output folder\n\n")

# Display suspicious IPs if any
if (anomaly_report$summary$total_suspicious_ips > 0) {
  cat("\nTop Suspicious IPs:\n")
  suspicious <- anomaly_report$ip_anomalies %>%
    filter(is_suspicious) %>%
    select(ip_address, request_count, error_rate, suspicion_reason) %>%
    head(5)
  print(suspicious)
  cat("\n")
}

# Step 3: Generate Visualizations
cat("=======================================================\n")
cat("STEP 3: Generating Visualizations\n")
cat("=======================================================\n")
source("3_visualization.R")

cat("Creating visualizations...\n")
generate_all_plots(log_df, anomaly_report)

cat("\n=======================================================\n")
cat("  Analysis Complete!                                   \n")
cat("=======================================================\n\n")

cat("Output files generated:\n")
cat("1. Parsed data: output/parsed_logs.csv\n")
cat("2. Anomaly reports: output/*_anomalies.csv\n")
cat("3. Visualizations: plots/*.png\n\n")

cat("Next steps:\n")
cat("- Review the visualizations in the plots/ folder\n")
cat("- Examine anomaly reports in the output/ folder\n")
cat("- Investigate flagged suspicious IPs and error patterns\n\n")

cat("Thank you for using the Log Analysis System!\n")
