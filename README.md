# Raspberry Pi Zero 2 W Kiosk

A lightweight kiosk setup for Raspberry Pi Zero 2 W that displays a Home Assistant dashboard in full-screen Chromium browser.

## Features

- **Minimal system**: Removes unnecessary packages (Bluetooth, audio, LibreOffice, etc.)
- **Auto-start**: Automatically launches Chromium in kiosk mode on boot
- **Optimized display**: Configured for 1024x600 HDMI displays
- **Low resource usage**: Uses Openbox window manager and FKMS video driver
- **Headless**: No unnecessary services running in the background

## Requirements

- Raspberry Pi Zero 2 W
- Raspberry Pi OS (64-bit recommended)
- HDMI display (optimized for 1024x600 resolution)
- Network connectivity to reach Home Assistant instance

## Installation

1. **Flash Raspberry Pi OS** to your SD card

2. **Enable SSH** (if needed) by creating an empty `ssh` file in the boot partition

3. **Boot the Pi** and SSH into it:
   ```bash
   ssh pi@raspberrypi.local
   ```

4. **Download and run the installer** as root:
   ```bash
   sudo bash install.sh
   ```

5. The system will automatically **reboot** when installation completes

## Configuration

Edit the variables at the top of `install.sh` before running:

```bash
HA_URL="http://homeassistant.local:8123"  # Your Home Assistant URL
```

### Display Configuration

The script configures HDMI for 1024x600 resolution by default. To change this, modify these values in the script:

```bash
hdmi_cvt=1024 600 60 6 0 0 0
```

For other resolutions, adjust the first two numbers (width height).

## What Gets Installed

### Packages Added
- `xserver-xorg` - X Window System
- `openbox` - Lightweight window manager
- `chromium` - Web browser
- `unclutter` - Hides mouse cursor when idle
- `fonts-dejavu` - Better font rendering

### Packages Removed
- Bluetooth stack
- Audio systems (ALSA, PulseAudio, PipeWire)
- Desktop environment (LightDM)
- Office software (LibreOffice)
- Development tools (Wolfram, Scratch)
- Printing services (CUPS)

### System Changes
- Disables Bluetooth at firmware level
- Enables FKMS video driver
- Configures 128MB GPU memory
- Sets up auto-login and auto-start X
- Disables screen blanking and power management
- Configures systemd-networkd for networking

## Chromium Kiosk Settings

The browser launches with these optimizations:
- `--kiosk` - Full-screen mode, no UI
- `--incognito` - No cache/history
- `--disable-gpu` - Software rendering (more stable on Pi Zero 2 W)
- `--disk-cache-dir=/tmp/chromium` - Cache in RAM
- Disabled: infobars, session restore, translate UI, dev-shm

## Post-Installation

After reboot, the system will:
1. Auto-login to the console
2. Start X Window System
3. Launch Openbox
4. Open Chromium in kiosk mode showing your Home Assistant dashboard

## Troubleshooting

### Screen is blank after reboot
- Check HDMI cable connection
- Try different HDMI port on display
- Verify display supports 1024x600 resolution

### Chromium doesn't load Home Assistant
- Verify `HA_URL` is correct
- Check network connectivity: `ping homeassistant.local`
- Check Chromium logs: `journalctl -u user@1000`

### Display resolution is wrong
- Edit `/boot/firmware/config.txt`
- Modify `hdmi_cvt` line with your display's native resolution
- Reboot


## License

MIT

## Author

Created for headless Home Assistant display panels.
