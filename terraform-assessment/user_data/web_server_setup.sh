#!/bin/bash

# Update system packages
yum update -y

# Install Apache web server
yum install -y httpd

# Get instance metadata
INSTANCE_ID=$(ec2-metadata --instance-id | cut -d " " -f 2)
AVAILABILITY_ZONE=$(ec2-metadata --availability-zone | cut -d " " -f 2)
PRIVATE_IP=$(ec2-metadata --local-ipv4 | cut -d " " -f 2)

# Create a custom HTML page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechCorp Web Server</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
            text-align: center;
            max-width: 600px;
        }
        h1 {
            color: #667eea;
            margin-bottom: 20px;
        }
        .info {
            background: #f7f7f7;
            padding: 20px;
            border-radius: 5px;
            margin: 20px 0;
            text-align: left;
        }
        .info-row {
            margin: 10px 0;
            padding: 10px;
            border-left: 4px solid #667eea;
        }
        .label {
            font-weight: bold;
            color: #333;
        }
        .value {
            color: #666;
            font-family: monospace;
        }
        .status {
            display: inline-block;
            background: #4CAF50;
            color: white;
            padding: 8px 16px;
            border-radius: 20px;
            margin-top: 20px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 TechCorp Web Application</h1>
        <p>Welcome to the TechCorp scalable web infrastructure!</p>
        
        <div class="info">
            <div class="info-row">
                <span class="label">Instance ID:</span>
                <span class="value">$INSTANCE_ID</span>
            </div>
            <div class="info-row">
                <span class="label">Availability Zone:</span>
                <span class="value">$AVAILABILITY_ZONE</span>
            </div>
            <div class="info-row">
                <span class="label">Private IP:</span>
                <span class="value">$PRIVATE_IP</span>
            </div>
        </div>
        
        <div class="status">✓ Server Running</div>
        <p style="margin-top: 20px; color: #666; font-size: 14px;">
            Deployed via Terraform | Load Balanced Infrastructure
        </p>
    </div>
</body>
</html>
EOF

# Enable password authentication for SSH
useradd -m techcorp
echo "techcorp:TechCorp2024!" | chpasswd
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Create a health check endpoint
echo "OK" > /var/www/html/health.html