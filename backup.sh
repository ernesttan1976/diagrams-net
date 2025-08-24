#!/bin/bash

# Set Docker path for custom installation
export PATH="/Volumes/myssd/CustomApps/Docker.app/Contents/Resources/bin:$PATH"

# Backup script for diagrams.net deployment
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="./backups/$DATE"
RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-30}

echo "Starting backup at $(date)"

# Create backup directory
mkdir -p $BACKUP_DIR

# Backup diagrams directory
if [ -d "./diagrams" ]; then
    echo "Backing up diagrams..."
    tar -czf $BACKUP_DIR/diagrams_$DATE.tar.gz ./diagrams
fi

# Backup database
echo "Backing up database..."
docker exec diagrams-db pg_dump -U diagrams_user diagrams > $BACKUP_DIR/database_$DATE.sql

# Backup configuration files
echo "Backing up configuration..."
tar -czf $BACKUP_DIR/config_$DATE.tar.gz ./nginx.conf ./docker-compose.yml

# Create backup manifest
echo "Creating backup manifest..."
cat > $BACKUP_DIR/manifest.txt << EOF
Backup created: $DATE
Contents:
- diagrams_$DATE.tar.gz
- database_$DATE.sql
- config_$DATE.tar.gz
EOF

# Clean up old backups
echo "Cleaning up backups older than $RETENTION_DAYS days..."
find ./backups -type d -mtime +$RETENTION_DAYS -exec rm -rf {} \; 2>/dev/null

echo "Backup completed: $BACKUP_DIR"
echo "Total backup size: $(du -sh $BACKUP_DIR | cut -f1)"
