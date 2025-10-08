# Log File Analysis and Anomaly Detection

A comprehensive R-based project for parsing, analyzing, and detecting anomalies in system log files.

## Project Overview

This project provides a complete pipeline for log file analysis including:
- **Log Parsing**: Extract and structure log data from text files
- **Anomaly Detection**: Identify unusual patterns using statistical methods
- **Visualization**: Create comprehensive visual reports of findings

## Project Structure

```
Log_File_Analysis_Project/
├── data/
│   └── sample_log.txt          # Sample log file for testing
├── scripts/
│   ├── 1_log_parser.R          # Log file parsing functions
│   ├── 2_anomaly_detection.R   # Anomaly detection algorithms
│   └── 3_visualization.R       # Visualization and reporting
├── output/
│   └── (generated CSV and RDS files)
├── plots/
│   └── (generated visualization plots)
└── README.md
```

## Features

### 1. Log Parsing (`1_log_parser.R`)
- Extracts timestamps, log levels, IP addresses, and messages
- Handles multiple log formats
- Generates structured data frames for analysis
- Calculates basic statistics

**Supported Log Levels:**
- INFO
- WARNING
- ERROR
- CRITICAL
- DEBUG

### 2. Anomaly Detection (`2_anomaly_detection.R`)

#### Time-Based Anomalies
- Detects unusual spikes or drops in log activity
- Uses IQR (Interquartile Range) method
- Identifies both high and low activity periods

#### Error Rate Anomalies
- Monitors error rates over time
- Uses z-score statistical method
- Classifies severity levels (Critical, High, Normal)

#### IP-Based Anomalies
- Identifies suspicious IP addresses
- Detects high request rates
- Flags IPs with high error rates

#### Message Pattern Anomalies
- Finds repeated error messages
- Identifies error patterns that occur excessively
- Useful for detecting recurring issues

### 3. Visualization (`3_visualization.R`)

Generates the following visualizations:
1. **Timeline Chart**: Log activity over time by level
2. **Level Distribution**: Pie chart of log level proportions
3. **Time Anomalies**: Line plot highlighting unusual activity
4. **Error Rate Plot**: Error rate trends with anomaly markers
5. **Suspicious IPs**: Bar chart of problematic IP addresses
6. **Activity Heatmap**: Hour-by-day activity patterns
7. **Error Patterns**: Most frequent error messages
8. **Dashboard**: Combined overview of key metrics

## Installation

### Required R Packages

```r
install.packages(c(
  "tidyverse",
  "lubridate",
  "stringr",
  "scales",
  "gridExtra",
  "RColorBrewer",
  "anomalize"
))
```

## Usage

### Method 1: Run Individual Scripts

```r
# Set working directory
setwd("Log_File_Analysis_Project/scripts")

# Step 1: Parse log file
source("1_log_parser.R")
log_df <- parse_log_file("../data/sample_log.txt")

# Step 2: Detect anomalies
source("2_anomaly_detection.R")
anomaly_report <- generate_anomaly_report(log_df)

# Step 3: Generate visualizations
source("3_visualization.R")
generate_all_plots(log_df, anomaly_report)
```

### Method 2: Run Complete Pipeline

```r
# Run all scripts in sequence
setwd("Log_File_Analysis_Project/scripts")

# Execute complete analysis
source("1_log_parser.R")
source("2_anomaly_detection.R")
source("3_visualization.R")
```

### Method 3: Using Your Own Log Files

```r
# Parse your log file
log_df <- parse_log_file("path/to/your/logfile.txt")

# Generate analysis
anomaly_report <- generate_anomaly_report(log_df)
generate_all_plots(log_df, anomaly_report, output_dir = "path/to/output")
```

## Output Files

### CSV Files (in `output/`)
- `parsed_logs.csv`: Structured log data
- `time_anomalies.csv`: Time-based anomaly results
- `error_anomalies.csv`: Error rate anomaly results
- `ip_anomalies.csv`: Suspicious IP analysis
- `message_anomalies.csv`: Repeated error patterns

### RDS Files (in `output/`)
- `parsed_logs.rds`: R data frame of parsed logs
- `anomaly_report.rds`: Complete anomaly detection results

### Plots (in `plots/`)
- `00_dashboard.png`: Overview dashboard
- `01_timeline.png`: Activity timeline
- `02_level_distribution.png`: Log level distribution
- `03_time_anomalies.png`: Time-based anomalies
- `04_error_anomalies.png`: Error rate anomalies
- `05_suspicious_ips.png`: Suspicious IP addresses
- `06_activity_heatmap.png`: Activity heatmap
- `07_error_patterns.png`: Repeated error patterns

## Understanding the Analysis

### What to Look For

1. **High Activity Anomalies**: Sudden spikes in log volume may indicate:
   - DDoS attacks
   - System malfunctions
   - Unusual user behavior

2. **Error Rate Spikes**: Increased error rates suggest:
   - Service disruptions
   - Configuration issues
   - External dependency failures

3. **Suspicious IPs**: IPs with unusual patterns might indicate:
   - Brute force attacks
   - Automated scanning
   - Malicious activity

4. **Repeated Error Patterns**: Common errors that need attention:
   - Recurring bugs
   - Configuration problems
   - Resource constraints

## Customization

### Adjusting Anomaly Sensitivity

In `2_anomaly_detection.R`, you can modify detection thresholds:

```r
# IQR method (default: 1.5)
is_anomaly = count < (Q1 - 1.5 * IQR_value) | count > (Q3 + 1.5 * IQR_value)

# Z-score method (default: 2 standard deviations)
is_anomaly = abs(z_score) > 2
```

### Custom Log Format

Modify the regex patterns in `1_log_parser.R`:

```r
timestamp_pattern <- "your_timestamp_regex"
level_pattern <- "your_level_regex"
ip_pattern <- "your_ip_regex"
```

## Example Use Cases

1. **Security Monitoring**: Detect potential security threats
2. **Performance Analysis**: Identify system bottlenecks
3. **Error Tracking**: Monitor application health
4. **Capacity Planning**: Understand usage patterns
5. **Compliance Auditing**: Generate reports for compliance

## Troubleshooting

### Issue: Log file not parsing correctly
- Check the log format matches expected pattern
- Verify timestamp format in your logs
- Adjust regex patterns in `1_log_parser.R`

### Issue: No anomalies detected
- Adjust sensitivity thresholds
- Verify sufficient data volume
- Check for data quality issues

### Issue: Visualizations not generating
- Ensure all required packages are installed
- Check that output directories exist
- Verify data has been parsed correctly

## Best Practices

1. **Regular Analysis**: Run analysis daily or weekly
2. **Threshold Tuning**: Adjust based on your environment
3. **Review Flagged Items**: Investigate all detected anomalies
4. **Historical Comparison**: Compare with previous periods
5. **Documentation**: Keep notes on known patterns

## Future Enhancements

Potential improvements to consider:
- Machine learning-based anomaly detection
- Real-time log streaming analysis
- Integration with alerting systems
- Web-based dashboard
- Multi-file batch processing
- Custom alert rules engine

## License

This project is provided as-is for educational and analytical purposes.

## Support

For questions or issues:
1. Check the troubleshooting section
2. Review the example usage
3. Verify your R environment and package versions

## Version History

- **v1.0**: Initial release with core functionality
  - Log parsing
  - Anomaly detection (time, error, IP, message)
  - Comprehensive visualizations

---

**Happy Log Analyzing!**
