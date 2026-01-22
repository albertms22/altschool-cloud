#!/bin/bash

# Update system packages
yum update -y

# Install PostgreSQL
amazon-linux-extras install postgresql14 -y
yum install -y postgresql-server postgresql-contrib

# Initialize PostgreSQL database
postgresql-setup initdb

# Configure PostgreSQL to accept connections
# Edit pg_hba.conf to allow password authentication
cat >> /var/lib/pgsql/data/pg_hba.conf <<EOF

# Custom configurations
host    all             all             10.0.0.0/16            md5
EOF

# Edit postgresql.conf to listen on all interfaces
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /var/lib/pgsql/data/postgresql.conf

# Start and enable PostgreSQL
systemctl start postgresql
systemctl enable postgresql

# Create database and user
sudo -u postgres psql <<EOF
-- Create a database
CREATE DATABASE techcorp_db;

-- Create a user with password
CREATE USER techcorp_user WITH PASSWORD 'TechCorp2024!';

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE techcorp_db TO techcorp_user;

-- Create a sample table
\c techcorp_db
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO users (username, email) VALUES 
    ('admin', 'admin@techcorp.com'),
    ('john_doe', 'john@techcorp.com'),
    ('jane_smith', 'jane@techcorp.com');

-- Grant table permissions
GRANT ALL PRIVILEGES ON TABLE users TO techcorp_user;
GRANT USAGE, SELECT ON SEQUENCE users_id_seq TO techcorp_user;
EOF

# Enable password authentication for SSH
useradd -m techcorp
echo "techcorp:TechCorp2024!" | chpasswd
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

# Log installation completion
echo "PostgreSQL installation and configuration completed" > /var/log/db_setup.log
date >> /var/log/db_setup.log