#!/bin/bash
# Set custom DNS - handles both dhclient and systemd-resolved instances

DNS_SERVER="172.27.18.87"
FALLBACK_DNS="169.254.169.253"
DOMAIN="sucofindo.co.id"

echo "=== Setting custom DNS to $DNS_SERVER ==="

# Detect which DNS manager is in use
if grep -q "dhclient" /etc/resolv.conf 2>/dev/null; then
    echo "[*] Detected: dhclient"

    # Edit resolv.conf nameserver
    sed -i "s/^nameserver.*/nameserver $DNS_SERVER/" /etc/resolv.conf

    # Make persistent via dhclient config
    mkdir -p /etc/dhcp
    cat > /etc/dhcp/dhclient.conf <<EOF
supersede domain-name-servers $DNS_SERVER;
supersede domain-search "$DOMAIN";
EOF
    echo "[OK] /etc/resolv.conf updated + dhclient.conf persistent"

elif grep -q "127.0.0.53" /etc/resolv.conf 2>/dev/null || systemctl is-active systemd-resolved &>/dev/null; then
    echo "[*] Detected: systemd-resolved"

    # Edit systemd-resolved config
    sed -i "s/^#\?DNS=.*/DNS=$DNS_SERVER/" /etc/systemd/resolved.conf
    sed -i "s/^#\?FallbackDNS=.*/FallbackDNS=$FALLBACK_DNS/" /etc/systemd/resolved.conf
    sed -i "s/^#\?Domains=.*/Domains=$DOMAIN/" /etc/systemd/resolved.conf

    systemctl restart systemd-resolved
    echo "[OK] /etc/systemd/resolved.conf updated + restarted"

else
    echo "[*] Unknown DNS manager, editing resolv.conf directly"
    sed -i "s/^nameserver.*/nameserver $DNS_SERVER/" /etc/resolv.conf
    echo "[OK] /etc/resolv.conf updated"
fi

# Verify
echo ""
echo "=== Verification ==="
cat /etc/resolv.conf
echo ""
echo "Done."
