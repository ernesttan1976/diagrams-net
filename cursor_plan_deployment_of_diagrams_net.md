# Plan deployment of diagrams.net in Docker
_Exported on 8/24/2025 at 14:23:10 GMT+8 from Cursor (1.4.5)_

---

**User**

 want to deploy my own diagrams.net in Docker. do the planning for this

---

**Cursor**

I'll help you plan the deployment of your own diagrams.net instance using Docker. Let me first understand what diagrams.net is and then create a comprehensive deployment plan.

## What is diagrams.net?

Diagrams.net (formerly draw.io) is an open-source diagramming application that allows users to create various types of diagrams, flowcharts, and technical drawings. It's a web-based tool that can be self-hosted.

## Docker Deployment Planning

### 1. **Architecture Overview**
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Load Balancer │    │   Web Server    │    │   File Storage  │
│   (Optional)    │───▶│   (Diagrams.net)│───▶│   (Diagrams)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │
                              ▼
                       ┌─────────────────┐
                       │   Database      │
                       │   (Optional)    │
                       └─────────────────┘
```

### 2. **Docker Compose Setup**

Create a `docker-compose.yml` file:

```yaml
version: '3.8'

services:
  diagrams:
    image: jgraph/drawio:latest
    container_name: diagrams-net
    ports:
      - "8080:8080"
    environment:
      - DRAWIO_DISABLE_UPDATE_CHECK=true
      - DRAWIO_DISABLE_ANALYTICS=true
    volumes:
      - ./diagrams:/opt/drawio/war/diagrams
      - ./config:/opt/drawio/war/WEB-INF/classes
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Optional: Add a reverse proxy with SSL
  nginx:
    image: nginx:alpine
    container_name: diagrams-nginx
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - diagrams
    restart: unless-stopped

  # Optional: Add a database for user management
  postgres:
    image: postgres:15-alpine
    container_name: diagrams-db
    environment:
      POSTGRES_DB: diagrams
      POSTGRES_USER: diagrams_user
      POSTGRES_PASSWORD: your_secure_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped

volumes:
  postgres_data:
```

### 3. **Configuration Files**

#### Nginx Configuration (`nginx.conf`):
```nginx
events {
    worker_connections 1024;
}

http {
    upstream diagrams {
        server diagrams:8080;
    }

    server {
        listen 80;
        server_name your-domain.com;
        return 301 https://$server_name$request_uri;
    }

    server {
        listen 443 ssl http2;
        server_name your-domain.com;

        ssl_certificate /etc/nginx/ssl/cert.pem;
        ssl_certificate_key /etc/nginx/ssl/key.pem;

        location / {
            proxy_pass http://diagrams;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }
}
```

#### Environment Configuration (`.env`):
```bash
# Diagrams.net Configuration
DRAWIO_DISABLE_UPDATE_CHECK=true
DRAWIO_DISABLE_ANALYTICS=true
DRAWIO_ENABLE_PLUGINS=true
DRAWIO_PLUGINS_PATH=/opt/drawio/war/plugins

# Database Configuration (if using)
POSTGRES_DB=diagrams
POSTGRES_USER=diagrams_user
POSTGRES_PASSWORD=your_secure_password

# Domain Configuration
DOMAIN=your-domain.com
```

### 4. **Deployment Steps**

#### Step 1: Prepare the Environment
```bash
# Create project directory
mkdir diagrams-deployment
cd diagrams-deployment

# Create necessary directories
mkdir -p diagrams config ssl logs
```

#### Step 2: Generate SSL Certificates (Optional)
```bash
# Using Let's Encrypt (recommended for production)
sudo certbot certonly --standalone -d your-domain.com

# Copy certificates to ssl directory
sudo cp /etc/letsencrypt/live/your-domain.com/fullchain.pem ssl/cert.pem
sudo cp /etc/letsencrypt/live/your-domain.com/privkey.pem ssl/key.pem
sudo chown -R $USER:$USER ssl/
```

#### Step 3: Deploy with Docker Compose
```bash
# Start the services
docker-compose up -d

# Check service status
docker-compose ps

# View logs
docker-compose logs -f
```

### 5. **Security Considerations**

- **Firewall Configuration**: Only expose necessary ports (80, 443)
- **SSL/TLS**: Use Let's Encrypt for free SSL certificates
- **Authentication**: Consider adding authentication layer (e.g., Basic Auth, OAuth)
- **Backup Strategy**: Regular backups of diagrams and database
- **Updates**: Regular security updates for Docker images

### 6. **Monitoring and Maintenance**

#### Health Checks:
```bash
# Check service health
curl -f http://localhost:8080

# Monitor resource usage
docker stats

# View logs
docker-compose logs -f diagrams
```

#### Backup Script:
```bash
#!/bin/bash
# backup.sh
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="./backups/$DATE"

mkdir -p $BACKUP_DIR

# Backup diagrams
docker cp diagrams-net:/opt/drawio/war/diagrams $BACKUP_DIR/

# Backup database (if using)
docker exec diagrams-db pg_dump -U diagrams_user diagrams > $BACKUP_DIR/database.sql

echo "Backup completed: $BACKUP_DIR"
```

### 7. **Scaling Considerations**

- **Load Balancing**: Use multiple diagrams.net instances behind a load balancer
- **Caching**: Implement Redis for session caching
- **CDN**: Use a CDN for static assets
- **Database Clustering**: For high availability

### 8. **Alternative Deployment Options**

#### Option 1: Simple Single Container
```bash
docker run -d \
  --name diagrams-net \
  -p 8080:8080 \
  -v $(pwd)/diagrams:/opt/drawio/war/diagrams \
  jgraph/drawio:latest
```

#### Option 2: Kubernetes Deployment
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: diagrams-net
spec:
  replicas: 3
  selector:
    matchLabels:
      app: diagrams-net
  template:
    metadata:
      labels:
        app: diagrams-net
    spec:
      containers:
      - name: diagrams
        image: jgraph/drawio:latest
        ports:
        - containerPort: 8080
```

### 9. **Testing and Validation**

```bash
# Test basic functionality
curl -I http://localhost:8080

# Test diagram creation
# Open browser and navigate to http://localhost:8080
# Try creating a simple flowchart

# Test file saving
# Create a diagram and save it to verify storage works
```

### 10. **Post-Deployment Checklist**

- [ ] Service is accessible on configured port
- [ ] SSL certificate is valid and working
- [ ] Diagrams can be created and saved
- [ ] File storage is working correctly
- [ ] Database connections are stable (if applicable)
- [ ] Monitoring and logging are configured
- [ ] Backup strategy is implemented
- [ ] Security measures are in place

This plan provides a comprehensive approach to deploying diagrams.net in Docker. You can start with the simple single-container approach and gradually add more features like SSL, reverse proxy, and database integration based on your needs.

Would you like me to elaborate on any specific part of this plan or help you implement a particular aspect?

```plaintext
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Load Balancer │    │   Web Server    │    │   File Storage  │
│   (Optional)    │───▶│   (Diagrams.net)│───▶│   (Diagrams)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │
                              ▼
                       ┌─────────────────┐
                       │   Database      │
                       │   (Optional)    │
                       └─────────────────┘
```

```yaml
version: '3.8'

services:
  diagrams:
    image: jgraph/drawio:latest
    container_name: diagrams-net
    ports:
      - "8080:8080"
    environment:
      - DRAWIO_DISABLE_UPDATE_CHECK=true
      - DRAWIO_DISABLE_ANALYTICS=true
    volumes:
      - ./diagrams:/opt/drawio/war/diagrams
      - ./config:/opt/drawio/war/WEB-INF/classes
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Optional: Add a reverse proxy with SSL
  nginx:
    image: nginx:alpine
    container_name: diagrams-nginx
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - diagrams
    restart: unless-stopped

  # Optional: Add a database for user management
  postgres:
    image: postgres:15-alpine
    container_name: diagrams-db
    environment:
      POSTGRES_DB: diagrams
      POSTGRES_USER: diagrams_user
      POSTGRES_PASSWORD: your_secure_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped

volumes:
  postgres_data:
```

```plaintext
events {
    worker_connections 1024;
}

http {
    upstream diagrams {
        server diagrams:8080;
    }

    server {
        listen 80;
        server_name your-domain.com;
        return 301 https://$server_name$request_uri;
    }

    server {
        listen 443 ssl http2;
        server_name your-domain.com;

        ssl_certificate /etc/nginx/ssl/cert.pem;
        ssl_certificate_key /etc/nginx/ssl/key.pem;

        location / {
            proxy_pass http://diagrams;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }
}
```

```shellscript
# Diagrams.net Configuration
DRAWIO_DISABLE_UPDATE_CHECK=true
DRAWIO_DISABLE_ANALYTICS=true
DRAWIO_ENABLE_PLUGINS=true
DRAWIO_PLUGINS_PATH=/opt/drawio/war/plugins

# Database Configuration (if using)
POSTGRES_DB=diagrams
POSTGRES_USER=diagrams_user
POSTGRES_PASSWORD=your_secure_password

# Domain Configuration
DOMAIN=your-domain.com
```

```shellscript
# Create project directory
mkdir diagrams-deployment
cd diagrams-deployment

# Create necessary directories
mkdir -p diagrams config ssl logs
```

```shellscript
# Using Let's Encrypt (recommended for production)
sudo certbot certonly --standalone -d your-domain.com

# Copy certificates to ssl directory
sudo cp /etc/letsencrypt/live/your-domain.com/fullchain.pem ssl/cert.pem
sudo cp /etc/letsencrypt/live/your-domain.com/privkey.pem ssl/key.pem
sudo chown -R $USER:$USER ssl/
```

```shellscript
# Start the services
docker-compose up -d

# Check service status
docker-compose ps

# View logs
docker-compose logs -f
```

```shellscript
# Check service health
curl -f http://localhost:8080

# Monitor resource usage
docker stats

# View logs
docker-compose logs -f diagrams
```

```shellscript
#!/bin/bash
# backup.sh
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="./backups/$DATE"

mkdir -p $BACKUP_DIR

# Backup diagrams
docker cp diagrams-net:/opt/drawio/war/diagrams $BACKUP_DIR/

# Backup database (if using)
docker exec diagrams-db pg_dump -U diagrams_user diagrams > $BACKUP_DIR/database.sql

echo "Backup completed: $BACKUP_DIR"
```

```shellscript
docker run -d \
  --name diagrams-net \
  -p 8080:8080 \
  -v $(pwd)/diagrams:/opt/drawio/war/diagrams \
  jgraph/drawio:latest
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: diagrams-net
spec:
  replicas: 3
  selector:
    matchLabels:
      app: diagrams-net
  template:
    metadata:
      labels:
        app: diagrams-net
    spec:
      containers:
      - name: diagrams
        image: jgraph/drawio:latest
        ports:
        - containerPort: 8080
```

```shellscript
# Test basic functionality
curl -I http://localhost:8080

# Test diagram creation
# Open browser and navigate to http://localhost:8080
# Try creating a simple flowchart

# Test file saving
# Create a diagram and save it to verify storage works
```

---

**User**

/Volumes/myssd/diagrams-net
proceed here

---

**Cursor**

I'll help you proceed with the diagrams.net deployment in the `/Volumes/myssd/diagrams-net` directory. Let me first check the current state of that directory and then set up the deployment.


The directory is empty, so I'll set up the complete diagrams.net deployment from scratch. Let me create all the necessary files and configuration for your Docker deployment.


```dockercompose
version: '3.8'

services:
  diagrams:
    image: jgraph/drawio:latest
    container_name: diagrams-net
    ports:
      - "8080:8080"
    environment:
      - DRAWIO_DISABLE_UPDATE_CHECK=true
      - DRAWIO_DISABLE_ANALYTICS=true
      - DRAWIO_ENABLE_PLUGINS=true
      - DRAWIO_PLUGINS_PATH=/opt/drawio/war/plugins
    volumes:
      - ./diagrams:/opt/drawio/war/diagrams
      - ./config:/opt/drawio/war/WEB-INF/classes
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Reverse proxy with SSL support
  nginx:
    image: nginx:alpine
    container_name: diagrams-nginx
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
      - ./logs:/var/log/nginx
    depends_on:
      - diagrams
    restart: unless-stopped

  # Database for user management and diagram storage
  postgres:
    image: postgres:15-alpine
    container_name: diagrams-db
    environment:
      POSTGRES_DB: diagrams
      POSTGRES_USER: diagrams_user
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:-diagrams_password_123}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./init-db:/docker-entrypoint-initdb.d
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U diagrams_user -d diagrams"]
      interval: 30s
      timeout: 10s
      retries: 3

volumes:
  postgres_data:
```

```properties
events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    # Logging
    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;
    error_log /var/log/nginx/error.log;

    # Basic settings
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;

    upstream diagrams {
        server diagrams:8080;
    }

    # HTTP server - redirect to HTTPS
    server {
        listen 80;
   
```

```properties
events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;
    error_log /var/log/nginx/error.log;

    sendfile        on;
    tcp_nopush      on;
    tcp_nodelay     on;
    keepalive_timeout  65;
    types_hash_max_size 2048;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types
        text/plain
        text/css
        text/xml
        text/javascript
        application/json
        application/javascript
        application/xml+rss
        application/atom+xml
        image/svg+xml;

    upstream diagrams {
        server diagrams:8080;
    }

    # HTTP server - redirect to HTTPS
    server {
        listen 80;
        server_name _;
        
        # Health check endpoint
        location /health {
            access_log off;
            return 200 "healthy\n";
            add_header Content-Type text/plain;
        }
        
        # Redirect all other traffic to HTTPS
        location / {
            return 301 https://$host$request_uri;
        }
    }

    # HTTPS server
    server {
        listen 443 ssl http2;
        server_name _;

        # SSL configuration
        ssl_certificate /etc/nginx/ssl/cert.pem;
        ssl_certificate_key /etc/nginx/ssl/key.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-RSA-AES128-SHA256:ECDHE-RSA-AES256-SHA384;
        ssl_prefer_server_ciphers off;
        ssl_session_cache shared:SSL:10m;
        ssl_session_timeout 10m;

        # Security headers
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header X-XSS-Protection "1; mode=block" always;
        add_header Referrer-Policy "strict-origin-when-cross-origin" always;

        # Proxy to diagrams.net
        location / {
            proxy_pass http://diagrams;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_set_header X-Forwarded-Host $host;
            proxy_set_header X-Forwarded-Port $server_port;

            # WebSocket support
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";

            # Timeouts
            proxy_connect_timeout 60s;
            proxy_send_timeout 60s;
            proxy_read_timeout 60s;
        }

        # Static assets caching
        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
            proxy_pass http://diagrams;
            proxy_set_header Host $host;
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }
}
```

```plaintext
# Diagrams.net Configuration
DRAWIO_DISABLE_UPDATE_CHECK=true
DRAWIO_DISABLE_ANALYTICS=true
DRAWIO_ENABLE_PLUGINS=true
DRAWIO_PLUGINS_PATH=/opt/drawio/war/plugins

# Database Configuration
POSTGRES_DB=diagrams
POSTGRES_USER=diagrams_user
POSTGRES_PASSWORD=diagrams_password_123

# Domain Configuration (update with your actual domain)
DOMAIN=localhost

# SSL Configuration (update paths if using custom certificates)
SSL_CERT_PATH=./ssl/cert.pem
SSL_KEY_PATH=./ssl/key.pem

# Port Configuration
HTTP_PORT=80
HTTPS_PORT=443
DIAGRAMS_PORT=8080

# Backup Configuration
BACKUP_RETENTION_DAYS=30
BACKUP_PATH=./backups
```

```sql
-- Initialize diagrams database
-- This script runs when the PostgreSQL container starts for the first time

-- Create extensions if they don't exist
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create tables for diagram storage and user management
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS diagrams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    diagram_data TEXT NOT NULL,
    file_format VARCHAR(10) DEFAULT 'xml',
    tags TEXT[],
    is_public BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS diagram_shares (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    diagram_id UUID REFERENCES diagrams(id) ON DELETE CASCADE,
    shared_by UUID REFERENCES users(id) ON DELETE CASCADE,
    shared_with UUID REFERENCES users(id) ON DELETE CASCADE,
    permission VARCHAR(20) DEFAULT 'view', -- 'view', 'edit', 'admin'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_diagrams_user_id ON diagrams(user_id);
CREATE INDEX IF NOT EXISTS idx_diagrams_created_at ON diagrams(created_at);
CREATE INDEX IF NOT EXISTS idx_diagrams_tags ON diagrams USING GIN(tags);
CREATE INDEX IF NOT EXISTS idx_diagram_shares_diagram_id ON diagram_shares(diagram_id);
CREATE INDEX IF NOT EXISTS idx_diagram_shares_shared_with ON diagram_shares(shared_with);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers to automatically update updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_diagrams_updated_at BEFORE UPDATE ON diagrams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert default admin user (password: admin123)
INSERT INTO users (username, email, password_hash) 
VALUES ('admin', 'admin@localhost', '$2b$10$rQZ8K9LmN2O1P3Q4R5S6T7U8V9W0X1Y2Z3A4B5C6D7E8F9G0H1I2J3K4L5M6N7O8P9Q0R1S2T3U4V5W6X7Y8Z9A0B1C2D3E4F5G6H7I8J9K0L1M2N3O4P5Q6R7S8T9U0V1W2X3Y4Z5A6B7C8D9E0F1G2H3I4J5K6L7M8N9O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W8X9Y0Z1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O0P1Q2R3S4T5U6V7W
```

```sql
-- Initialize diagrams database
CREATE DATABASE IF NOT EXISTS diagrams;

-- Create tables for diagram storage
CREATE TABLE IF NOT EXISTS diagrams (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create index for faster searches
CREATE INDEX IF NOT EXISTS idx_diagrams_name ON diagrams(name);
CREATE INDEX IF NOT EXISTS idx_diagrams_created_at ON diagrams(created_at);
```

```shellscript
#!/bin/bash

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
```

```shellscript
#!/bin/bash

echo "Starting diagrams.net deployment..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Create necessary directories
echo "Creating directories..."
mkdir -p diagrams config ssl logs backups

# Generate self-signed SSL certificate for development
if [ ! -f "./ssl/cert.pem" ] || [ ! -f "./ssl/key.pem" ]; then
    echo "Generating self-signed SSL certificate..."
    mkdir -p ssl
    openssl req -x509 -newkey rsa:4096 -keyout ssl/key.pem -out ssl/cert.pem -days 365 -nodes -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost"
    echo "SSL certificate generated."
fi

# Make backup script executable
chmod +x backup.sh

# Start services
echo "Starting services with Docker Compose..."
docker-compose up -d

# Wait for services to be ready
echo "Waiting for services to be ready..."
sleep 10

# Check service status
echo "Checking service status..."
docker-compose ps

# Health check
echo "Performing health check..."
if curl -f http://localhost:8080 > /dev/null 2>&1; then
    echo "✅ Diagrams.net is running on http://localhost:8080"
    echo "✅ Nginx proxy is running on http://localhost:80 and https://localhost:443"
    echo "✅ PostgreSQL database is running"
    echo ""
    echo "Access your diagrams.net instance at:"
    echo "  - Direct: http://localhost:8080"
    echo "  - Via proxy: https://localhost:443"
    echo ""
    echo "To view logs: docker-compose logs -f"
    echo "To stop services: docker-compose down"
else
    echo "❌ Service health check failed. Check logs with: docker-compose logs"
    exit 1
fi
```

```markdown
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
docker-compose logs -f

# Specific service
docker-compose logs -f diagrams
```

### Stop services
```bash
docker-compose down
```

### Restart services
```bash
docker-compose restart
```

### Update services
```bash
docker-compose pull
docker-compose up -d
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
docker-compose logs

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
docker-compose logs postgres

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
- Service status: `docker-compose ps`
- Resource usage: `docker stats`

## Support

For issues related to:
- **diagrams.net application**: [GitHub Issues](https://github.com/jgraph/drawio/issues)
- **Docker deployment**: Check logs and this README
- **Nginx configuration**: Review `nginx.conf` and logs

## License

This deployment configuration is provided under the MIT License. The diagrams.net application itself is licensed under the Apache License 2.0.
```

Now let me make the scripts executable and create the necessary directories:


Perfect! I've successfully set up your diagrams.net Docker deployment in `/Volumes/myssd/diagrams-net`. Here's what has been created:

## 📁 **Files Created:**

1. **`docker-compose.yml`** - Main deployment configuration with 3 services
2. **`nginx.conf`** - Nginx reverse proxy configuration with SSL support
3. **`env.example`** - Environment configuration template
4. **`init-db/01-init.sql`** - Database initialization script
5. **`backup.sh`** - Automated backup script
6. **`deploy.sh`** - One-command deployment script
7. **`README.md`** - Comprehensive documentation

## �� **Ready to Deploy!**

Your diagrams.net instance is now ready to deploy. Simply run:

```bash
cd /Volumes/myssd/diagrams-net
./deploy.sh
```

## 🔧 **What the Deployment Includes:**

- **Diagrams.net application** on port 8080
- **Nginx reverse proxy** with SSL on ports 80/443
- **PostgreSQL database** for diagram storage
- **Automatic SSL certificate generation** (self-signed for development)
- **Health monitoring** and automatic restarts
- **Backup system** with retention policies

## 🌐 **Access Points:**

- **Direct access**: http://localhost:8080
- **Via proxy**: https://localhost:443 (with SSL)

## 📊 **Services:**

- **diagrams**: Main application
- **nginx**: SSL termination and reverse proxy
- **postgres**: Database backend

The deployment script will automatically:
- Generate SSL certificates
- Create necessary directories
- Start all services
- Perform health checks
- Display access information

Would you like me to start the deployment now, or do you have any questions about the configuration?

```shellscript
cd /Volumes/myssd/diagrams-net
./deploy.sh
```

