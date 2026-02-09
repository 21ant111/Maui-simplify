#!/bin/bash
clear

# --- LOGO ---
echo -e "\e[36m"
cat << "EOF"
  __  __             _    _____ _                 _ _  __ _           _ 
 |  \/  |           (_)  / ____(_)               | (_)/ _(_)         | |
 | \  / | __ _ _   _ _  | (___  _ _ __ ___  _ __ | |_| |_ _  ___   __| |
 | |\/| |/ _` | | | | |  \___ \| | '_ ` _ \| '_ \| | |  _| |/ _ \ / _` |
 | |  | | (_| | |_| | |  ____) | | | | | | | |_) | | | | | |  __/| (_| |
 |_|  |_|\__,_|\__,_|_| |_____/|_|_| |_| |_| .__/|_|_|_| |_|\___| \__,_|
                                           | |                          
                                           |_|                          
EOF
echo -e "\e[0m"
echo -e "\e[1;33m >> Automated Maui Shell Builder for Ubuntu PRoot << \e[0m"

# 1. FIX SYSTEM ENVIRONMENT
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export LD_LIBRARY_PATH=/usr/lib/aarch64-linux-gnu:/usr/lib/x86_64-linux-gnu:/lib

# 2. INSTALL BASE TOOLS
echo "[*] Installing dependencies..."
apt update && apt install -y cmake extra-cmake-modules git build-essential \
libkf5i18n-dev libkf5config-dev libkf5coreaddons-dev libkf5windowsystem-dev \
libkf5solid-dev qtbase5-dev qtdeclarative5-dev libqt5svg5-dev libkf5kio-dev \
libkf5notifications-dev libkf5dbusaddons-dev libkf5wayland-dev nano \
libqt5x11extras5-dev libkf5package-dev libkf5declarative-dev libkf5plasma-dev

# 3. BUILD MAUIKIT CORE (The Foundation)
echo "[*] Building MauiKit Core..."
git clone --depth 1 https://github.com/Nitrux/maui-core.git
cd mauikit
# Sync version to prevent '1.2.1' errors in Maui Shell
sed -i 's/1.2.1/4.0.2/g' CMakeLists.txt
mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr .. && make -j$(nproc) install
cd ../..

# 4. BUILD MAUIKIT-CALENDAR (The "Surgical Scrub" Version)
echo "[*] Building MauiKit Calendar (Stripping PIM/Akonadi)..."
git clone --depth 1 https://github.com/Nitrux/mauikit-calendar.git
cd mauikit-calendar
sed -i 's/1.2.1/4.0.2/g' CMakeLists.txt
# Nuke PIM blocks
sed -i '/KPim/d; /Akonadi/d; /CalendarUtils/d; /Contacts/d' CMakeLists.txt
find src -name "CMakeLists.txt" -exec sed -i '/KPim/d; /Akonadi/d; /CalendarCore/d; /Contacts/d; /ConfigWidgets/d' {} +
mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr -DBUILD_AKONADI_plugin=OFF ..
make -j$(nproc) install
cd ../..

# 5. BUILD MAUI SHELL (The Interface & Cask Server)
echo "[*] Building Maui Shell..."
git clone --depth 1 https://github.com/Nitrux/maui-shell.git
cd maui-shell
# Ensure version match
sed -i 's/1.2.1/4.0.2/g' CMakeLists.txt
mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release ..
make -j1
make install

echo -e "\e[32m[!] ALL DONE! Launch Maui Shell with: cask -w\e[0m"

