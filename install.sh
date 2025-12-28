#!/bin/bash
set -e

### CONFIG ###
USER_NAME="${SUDO_USER:-$(logname)}"
USER_HOME="$(getent passwd "$USER_NAME" | cut -d: -f6)"

HA_URL="http://homeassistant.local:8123"
BOOTCFG="/boot/firmware/config.txt"

echo "== Raspberry Pi Zero 2 W Kiosk Setup =="

### 1. Update system ###
echo "[1/10] Updating system"
apt update
apt -y full-upgrade

### 2. Remove unnecessary packages ###
echo "[2/10] Removing unnecessary packages"
apt purge -y \
  bluetooth \
  bluez \
  modemmanager \
  triggerhappy \
  wolfram-engine \
  libreoffice* \
  scratch* \
  cups \
  avahi-daemon \
  alsa-utils \
  pulseaudio \
  pipewire \
  lightdm \
  network-manager \
  zenity || true

apt autoremove -y
apt autoclean

### 3. Enable systemd-networkd ###
echo "[3/10] Enabling systemd-networkd"
systemctl disable --now NetworkManager || true
systemctl enable systemd-networkd systemd-resolved
ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

### 4. Install kiosk packages ###
echo "[4/10] Installing X, Openbox, Chromium"
apt install -y \
  xserver-xorg \
  x11-xserver-utils \
  xinit \
  openbox \
  chromium \
  unclutter \
  dbus-x11 \
  fonts-dejavu

### 5. Disable Bluetooth at firmware level ###
echo "[5/10] Disabling Bluetooth"
grep -q "^dtoverlay=disable-bt" "$BOOTCFG" || echo "dtoverlay=disable-bt" >> "$BOOTCFG"

### 6. Configure FKMS + HDMI 1024x600 ###
echo "[6/10] Configuring HDMI + FKMS"

sed -i '/vc4-kms-v3d/d' "$BOOTCFG"
sed -i '/vc4-fkms-v3d/d' "$BOOTCFG"
sed -i '/hdmi_/d' "$BOOTCFG"
sed -i '/gpu_mem/d' "$BOOTCFG"

cat <<EOF >> "$BOOTCFG"

# ---- KIOSK VIDEO ----
dtoverlay=vc4-fkms-v3d
gpu_mem=128

hdmi_force_hotplug=1
hdmi_drive=2
disable_overscan=1

hdmi_group=2
hdmi_mode=87
hdmi_cvt=1024 600 60 6 0 0 0
EOF

### 7. X init configuration ###
echo "[7/10] Configuring X startup"

cat <<'EOF' > /home/$USER_NAME/.xinitrc
#!/bin/sh
xset s off
xset s noblank
xset -dpms
unclutter -idle 0.3 &
exec openbox-session
EOF

chmod +x /home/$USER_NAME/.xinitrc
chown $USER_NAME:$USER_NAME /home/$USER_NAME/.xinitrc

### 8. Openbox autostart (Chromium kiosk) ###
echo "[8/10] Configuring Openbox autostart"

mkdir -p /home/$USER_NAME/.config/openbox

cat <<EOF > /home/$USER_NAME/.config/openbox/autostart
#!/bin/sh
sleep 5
/usr/bin/chromium \\
  --kiosk \\
  --incognito \\
  --no-first-run \\
  --noerrdialogs \\
  --disable-infobars \\
  --disable-session-crashed-bubble \\
  --no-memcheck \\
  --disable-gpu \\
  --disable-gpu-compositing \\
  --disable-gpu-rasterization \\
  --disable-software-rasterizer \\
  --disable-dev-shm-usage \\
  --disable-features=TranslateUI,LowMemoryWarning \\
  --disk-cache-dir=/tmp/chromium \\
  $HA_URL &
EOF

chmod +x /home/$USER_NAME/.config/openbox/autostart
chown -R $USER_NAME:$USER_NAME /home/$USER_NAME/.config

### 9. Autostart X after console login ###
echo "[9/10] Enabling auto-start X"

cat <<'EOF' >> /home/$USER_NAME/.bash_profile
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx
fi
EOF

chown $USER_NAME:$USER_NAME /home/$USER_NAME/.bash_profile

### 10. Disable accessibility stack ###
echo "[10/10] Disabling AT-SPI"
cat <<EOF > /etc/profile.d/no-at-spi.sh
export NO_AT_BRIDGE=1
EOF

echo "======================================"
echo " Kiosk installation complete!"
echo " Rebooting in 5 seconds..."
sleep 5
reboot
