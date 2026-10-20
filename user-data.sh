

yum update -y

yum install -y httpd php php-mysqlnd

cat > /var/www/html/index.php << 'APPEOF'
<?php
$db_host = "${db_host}";
echo "<h1>Three-Tier App</h1>";
echo "<p>Server: " . gethostname() . "</p>";
echo "<p>Database: " . $db_host . "</p>";
?>
APPEOF

cat > /var/www/html/health << 'HEALTHEOF'
OK
HEALTHEOF

systemctl start httpd
systemctl enable httpd