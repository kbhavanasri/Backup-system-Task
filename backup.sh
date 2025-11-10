#!/bin/bash

# =========================
# CONFIGURATION
# =========================
SOURCE_DIR="$1"  # Folder to back up (passed as argument)
BACKUP_DIR="$(dirname "$0")/backups"  # Backups folder (inside same directory as script)
mkdir -p "$BACKUP_DIR"

# Number of backups to keep
DAILY_KEEP=7
WEEKLY_KEEP=4
MONTHLY_KEEP=3

# =========================
# STEP 1: CREATE BACKUP
# =========================
TIMESTAMP=$(date +"%Y-%m-%d-%H%M")
BACKUP_FILE="$BACKUP_DIR/backup-$TIMESTAMP.tar.gz"
CHECKSUM_FILE="$BACKUP_FILE.sha256"

echo "Creating backup..."
tar --exclude='.git' \
    --exclude='node_modules' \
    --exclude='.cache' \
    -czf "$BACKUP_FILE" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"

if [ $? -ne 0 ]; then
  echo "Backup creation failed!"
  exit 1
fi

# =========================
# STEP 2: CREATE CHECKSUM
# =========================
echo "Generating checksum..."
sha256sum "$BACKUP_FILE" > "$CHECKSUM_FILE"

echo "Backup created: $BACKUP_FILE"
echo "Checksum saved: $CHECKSUM_FILE"

# =========================
# STEP 3: VERIFY BACKUP
# =========================
echo "Verifying backup integrity..."
if sha256sum -c "$CHECKSUM_FILE"; then
    echo "Checksum verification passed."
else
    echo "Checksum verification failed!"
    exit 1
fi

# Try extracting one file to ensure tar is valid
echo "Testing tar extraction..."
tar -tzf "$BACKUP_FILE" > /dev/null
if [ $? -eq 0 ]; then
    echo "Backup integrity check passed."
else
    echo "Backup file appears corrupted."
    exit 1
fi

# =========================
# STEP 4: CLEAN OLD BACKUPS
# =========================
echo "Cleaning up old backups..."

# Function to delete old files, keeping only a set number
cleanup_old_backups() {
    TYPE=$1
    KEEP=$2
    PATTERN=$3

    FILES=($(ls -t $PATTERN 2>/dev/null))
    COUNT=${#FILES[@]}

    if [ $COUNT -gt $KEEP ]; then
        for (( i=$KEEP; i<$COUNT; i++ )); do
            echo "Deleting old $TYPE backup: ${FILES[$i]}"
            rm -f "${FILES[$i]}" "${FILES[$i]}.sha256"
        done
    fi
}

# 1. Daily backups (last 7 days)
cleanup_old_backups "daily" $DAILY_KEEP "$BACKUP_DIR/backup-*-*-*-*.tar.gz"

# 2. Weekly backups (every Sunday)
if [ "$(date +%u)" -eq 7 ]; then
    WEEKLY_FILE="$BACKUP_DIR/weekly-$(date +%Y-%m-%d).tar.gz"
    cp "$BACKUP_FILE" "$WEEKLY_FILE"
    sha256sum "$WEEKLY_FILE" > "$WEEKLY_FILE.sha256"
    cleanup_old_backups "weekly" $WEEKLY_KEEP "$BACKUP_DIR/weekly-*.tar.gz"
fi

# 3. Monthly backups (first day of the month)
if [ "$(date +%d)" -eq 01 ]; then
    MONTHLY_FILE="$BACKUP_DIR/monthly-$(date +%Y-%m).tar.gz"
    cp "$BACKUP_FILE" "$MONTHLY_FILE"
    sha256sum "$MONTHLY_FILE" > "$MONTHLY_FILE.sha256"
    cleanup_old_backups "monthly" $MONTHLY_KEEP "$BACKUP_DIR/monthly-*.tar.gz"
fi

echo "Cleanup completed."
echo "Backup operation completed successfully."