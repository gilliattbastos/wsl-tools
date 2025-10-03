HOSTS_FILE="/mnt/c/Windows/System32/drivers/etc/hosts"
ENTRY="127.0.0.1 maifir.local"

grep -qxF "$ENTRY" $HOSTS_FILE || echo "$ENTRY" | sudo tee -a $HOSTS_FILE
