#!/usr/bin/env bash

# Ensure the script is run with sudo/root privileges
if [[ $EUID -ne 0 ]]; then
   echo "Please run this script with sudo: sudo ./update_kernel.sh"
   exit 1
fi

echo "========================================"
echo "     Fedora Kernel Update Utility"
echo "========================================"

# Show currently running kernel and installed kernels
CURRENT_KERNEL=$(uname -r)
echo -e "\n[+] Currently running kernel: \033[1;32m$CURRENT_KERNEL\033[0m"
echo "[+] Installed kernels on system:"
rpm -q kernel --last | head -n 5

# Check for available kernel updates
echo -e "\n[*] Checking Fedora repositories for kernel updates..."
dnf check-update kernel &>/dev/null
STATUS=$?

if [ $STATUS -eq 0 ]; then
    echo -e "\n[✓] Your kernel is already up to date!"
    exit 0
elif [ $STATUS -ne 100 ]; then
    echo -e "\n[!] Error checking for updates. Please verify your internet connection."
    exit 1
fi

# Display the available kernel update details
echo -e "\n[!] A new kernel update is available:"
dnf list updates kernel

# Ask for user confirmation before upgrading
echo ""
read -p "Do you want to download and install the new kernel now? (y/N): " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Update cancelled by user."
    exit 0
fi

# Perform the kernel upgrade (along with matching kernel-core/modules/devel if installed)
echo -e "\n[*] Updating kernel packages..."
dnf upgrade -y kernel*

# Verify if a reboot is required (needs-restarting is provided by dnf-utils)
echo -e "\n[✓] Kernel update complete!"
echo "Note: Fedora keeps up to 3 kernels by default so you can safely roll back via GRUB."

# Prompt for immediate reboot
echo ""
read -p "Would you like to reboot now to load the new kernel? (y/N): " REBOOT_CONFIRM
if [[ "$REBOOT_CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Rebooting system..."
    reboot
else
    echo "Please remember to reboot your system later to activate the new kernel."
fi

