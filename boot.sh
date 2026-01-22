set -eu
export GITEA_WORK_DIR="/tmp/gitea"
export GITEA_CUSTOM="/tmp/gitea/custom"

mkdir -p /tmp/gitea/custom/conf
mkdir -p /tmp/gitea/data
mkdir -p /tmp/gitea/repos
mkdir -p /tmp/gitea/sessions

export GITEA__server__APP_DATA_PATH="/tmp/gitea/data"
export GITEA__repository__ROOT="/tmp/gitea/repos"
export GITEA__session__PROVIDER_CONFIG="/tmp/gitea/sessions"

if [ -z "${DATABASE_URL:-}" ]; then
  echo "ERROR: Brak DATABASE_URL (nie ma podpiętego Herok)"
  exit 1
fi

url="${DATABASE_URL}"
u="${url#*://}"          
userpass="${u%@*}"       
hostdb="${u#*@}"         
user="${userpass%%:*}"
pass="${userpass#*:}"

hostport="${hostdb%%/*}" 
dbname="${hostdb#*/}"    
dbname="${dbname%%\?*}"  

host="${hostport%%:*}"
port="${hostport#*:}"
if [ "$host" = "$port" ]; then
  port="5432"
fi

export GITEA__database__HOST="${host}:${port}"
export GITEA__database__NAME="${dbname}"
export GITEA__database__USER="${user}"
export GITEA__database__PASSWD="${pass}"

export GITEA__server__HTTP_PORT="${PORT}"
export GITEA__server__HTTP_LISTEN_PORT="${PORT}"

if [ -n "${APP_URL:-}" ]; then
  export GITEA__server__DOMAIN="${APP_URL}"
  export GITEA__server__ROOT_URL="https://${APP_URL}/"
fi

cat > /tmp/gitea/custom/conf/app.ini <<EOF
[server]
PROTOCOL = http
HTTP_ADDR = 0.0.0.0
HTTP_PORT = ${PORT}
DOMAIN = ${APP_URL}
ROOT_URL = https://${APP_URL}/
LANDING_PAGE = explore
DISABLE_SSH = true
START_SSH_SERVER = false
ENABLE_REVERSE_PROXY = true
ENABLE_USER_HEATMAP = false
DEFAULT_USER_VISIBILITY = public

[database]
DB_TYPE = postgres
HOST = ${GITEA__database__HOST}
NAME = ${GITEA__database__NAME}
USER = ${GITEA__database__USER}
PASSWD = ${GITEA__database__PASSWD}
SSL_MODE = require
[security]
INSTALL_LOCK = true

[ui]
SHOW_USER_HEATMAP = false
LANDING_PAGE = explore
SHOW_USER_HEATMAP = false
EOF
exec /usr/local/bin/gitea web

