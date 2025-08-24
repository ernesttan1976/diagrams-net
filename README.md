# Diagrams.net Docker Deployment

This repository contains a complete Docker deployment setup for [diagrams.net](https://diagrams.net/) (formerly draw.io), an open-source diagramming application.

## Features

- 🐳 **Docker-based deployment** with Docker Compose
- 🔒 **SSL/TLS support** with automatic certificate generation
- 🌐 **Nginx reverse proxy** with load balancing capabilities
- 🗄️ **PostgreSQL database** for diagram storage
- 📊 **Health monitoring** and automatic restarts
- 💾 **Automated backups** with retention policies
- 🔧 **Easy deployment** with single-command setup

## Prerequisites

- Docker and Docker Compose installed
- At least 2GB of available RAM
- Ports 80, 443, and 8080 available

## Quick Start

1. **Clone or navigate to this directory:**
   ```bash
   cd /Volumes/myssd/diagrams-net
   ```

2. **Deploy with one command:**
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

3. **Access your diagrams.net instance:**
   - Direct access: http://localhost:8080
   - Via proxy: https://localhost:443

## Manual Deployment

If you prefer to deploy manually:

1. **Create directories:**
   ```bash
   mkdir -p diagrams config ssl logs backups
   ```

2. **Generate SSL certificate (for development):**
   ```bash
   openssl req -x509 -newkey rsa:4096 -keyout ssl/key.pem -out ssl/cert.pem -days 365 -nodes -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost"
   ```

3. **Start services:**
   ```bash
   docker-compose up -d
   ```

## Configuration

### Environment Variables

Copy `env.example` to `.env` and customize:

```bash
cp env.example .env
# Edit .env with your preferred settings
```

### SSL Certificates

For production, replace the self-signed certificates in the `ssl/` directory with your actual SSL certificates.

### Domain Configuration

Update the `DOMAIN` variable in your `.env` file and modify `nginx.conf` accordingly.

## Services

- **diagrams**: Main diagrams.net application (port 8080)
- **nginx**: Reverse proxy with SSL termination (ports 80, 443)
- **postgres**: PostgreSQL database for diagram storage

## Management

### View logs
```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f diagrams
```

### Stop services
```bash
docker compose down
```

### Restart services
```bash
docker compose restart
```

### Update services
```bash
docker compose pull
docker compose up -d
```

## Backup and Recovery

### Automated backups
```bash
./backup.sh
```

### Manual backup
```bash
# Backup diagrams
tar -czf diagrams_backup.tar.gz ./diagrams

# Backup database
docker exec diagrams-db pg_dump -U diagrams_user diagrams > database_backup.sql
```

### Restore from backup
```bash
# Restore diagrams
tar -xzf diagrams_backup.tar.gz

# Restore database
docker exec -i diagrams-db psql -U diagrams_user diagrams < database_backup.sql
```

## Security Considerations

- Change default database passwords
- Use proper SSL certificates in production
- Configure firewall rules appropriately
- Regular security updates
- Monitor access logs

## Troubleshooting

### Service won't start
```bash
# Check Docker status
docker info

# Check service logs
docker compose logs

# Verify port availability
netstat -tulpn | grep :8080
```

### SSL certificate issues
```bash
# Regenerate self-signed certificate
rm ssl/cert.pem ssl/key.pem
./deploy.sh
```

### Database connection issues
```bash
# Check database logs
docker compose logs postgres

# Test database connection
docker exec -it diagrams-db psql -U diagrams_user -d diagrams
```

## Performance Tuning

- Adjust Nginx worker connections in `nginx.conf`
- Configure PostgreSQL memory settings
- Enable Docker resource limits
- Use SSD storage for better I/O performance

## Monitoring

- Health check endpoint: http://localhost/health
- Service status: `docker compose ps`
- Resource usage: `docker stats`

## Support

For issues related to:
- **diagrams.net application**: [GitHub Issues](https://github.com/jgraph/drawio/issues)
- **Docker deployment**: Check logs and this README
- **Nginx configuration**: Review `nginx.conf` and logs

## License

This deployment configuration is provided under the MIT License. The diagrams.net application itself is licensed under the Apache License 2.0.
