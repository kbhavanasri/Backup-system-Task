Automated Backup System

A. Project Overview

This Bash script automatically backs up a given folder, compresses it into a .tar.gz file, creates a checksum for verification, and deletes old backups to save space.
Useful for keeping important files safe and organized with minimal effort.

B. How to Use 

cd ~/OneDrive/Desktop/backup-system
chmod +x backup.sh

Create a Backup
./backup.sh /path/to/folder


Create a compressed backup

Generate a .sha256 checksum file

Verify integrity

Clean up old backups

C. How It Works

Rotation Rules:

Keep last 7 daily, 4 weekly, 3 monthly backups.

Older ones are deleted automatically.

Checksum:

Uses sha256sum to ensure the backup file isn’t corrupted.

Folder Structure:

backup-system/
├── backup.sh
└── backups/
    ├── backup-YYYY-MM-DD-HHMM.tar.gz
    └── backup-YYYY-MM-DD-HHMM.tar.gz.sha256

D. Design & Testing

Why this design: Simple, portable, and uses basic Bash tools (tar, sha256sum).
Challenges: Handling spaces in paths, verifying files.
Testing: Created a test folder, ran backups multiple times, verified checksum and deletion of old files.



E. Known Limitations

No --dry-run or restore feature yet

Works best in Linux/macOS or Git Bash

Needs enough disk space for one full backup

F. Example Commands 

mkdir test_folder
echo "Sample data" > test_folder/file.txt
./backup.sh test_folder
tar -xzf backups/backup-2025-11-07-1830.tar.gz -C /restore/location