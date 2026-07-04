#!/bin/bash
set -euxo pipefail

log() {
  echo "[user-data] $*"
}

log "Installing httpd, Java, and Tomcat"
dnf update -y
dnf install -y httpd java-17-amazon-corretto

TOMCAT_SVC=""
for pkg in tomcat10 tomcat9 tomcat; do
  if dnf install -y "$pkg"; then
    TOMCAT_SVC="$pkg"
    break
  fi
done

if [[ -z "$TOMCAT_SVC" ]]; then
  log "Failed to install Tomcat package"
  exit 1
fi

log "Using Tomcat service: ${TOMCAT_SVC}"

TOMCAT_WEBAPPS="/var/lib/tomcat/webapps"
if [[ ! -d "$TOMCAT_WEBAPPS" ]]; then
  TOMCAT_WEBAPPS="/usr/share/${TOMCAT_SVC}/webapps"
fi

mkdir -p "${TOMCAT_WEBAPPS}/ROOT/WEB-INF/classes"
cat > "${TOMCAT_WEBAPPS}/ROOT/index.jsp" <<'EOF'
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
  <head><title>Cursor App</title></head>
  <body>
    <h1>Java application is running</h1>
    <p>Traffic path: ALB -&gt; httpd -&gt; Tomcat -&gt; Java</p>
    <p>Host: <%= request.getServerName() %></p>
  </body>
</html>
EOF

cat > /etc/httpd/conf.d/app-proxy.conf <<'EOF'
ProxyPreserveHost On
ProxyRequests Off
ProxyPass / http://127.0.0.1:8080/
ProxyPassReverse / http://127.0.0.1:8080/
EOF

log "Starting Tomcat and httpd"
systemctl enable --now "${TOMCAT_SVC}"
systemctl enable --now httpd

for _ in $(seq 1 30); do
  if curl -sf http://127.0.0.1:8080/ >/dev/null; then
    log "Tomcat is ready"
    break
  fi
  sleep 5
done

systemctl restart httpd
log "Application stack setup complete"
