#!/bin/bash
# Nimbus Linux - fase 1 (arquivo unico)
# Este script cria sozinho todos os arquivos de configuracao e gera a ISO.
# Rode em Debian ou Ubuntu: sudo ./build.sh
set -e

if [ "$(id -u)" -ne 0 ]; then
    echo "Rode como root: sudo ./build.sh"
    exit 1
fi

cd "$(dirname "$0")"

# ---- 1. Cria os arquivos de configuracao ----
mkdir -p 'config/hooks/live'
cat > 'config/hooks/live/0100-nimbus.hook.chroot' <<'NIMBUS_EOF'
#!/bin/sh
# Ajustes finais dentro do sistema (roda no chroot durante o build)
set -e

# Idioma e teclado padrao
sed -i 's/^# *pt_BR.UTF-8 UTF-8/pt_BR.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
update-locale LANG=pt_BR.UTF-8

# Identidade do sistema
echo "nimbus" > /etc/hostname
cat > /etc/os-release <<'EOF'
PRETTY_NAME="Nimbus Linux 0.1"
NAME="Nimbus Linux"
VERSION_ID="0.1"
VERSION="0.1 (fase 1)"
ID=nimbus
ID_LIKE=debian
HOME_URL="https://nimbus-linux.example"
EOF

# Tela de login
cat > /etc/lightdm/lightdm-gtk-greeter.conf <<'EOF'
[greeter]
theme-name=Arc-Dark
icon-theme-name=Papirus-Dark
font-name=Inter 10
background=#1E2A3A
EOF

# Servicos que nao fazem falta num desktop leve
for svc in apt-daily.timer apt-daily-upgrade.timer man-db.timer e2scrub_all.timer; do
    systemctl disable "$svc" 2>/dev/null || true
done

# Menos swap agressivo e menos uso de CPU em segundo plano
cat > /etc/sysctl.d/99-nimbus.conf <<'EOF'
vm.swappiness=10
EOF

# Limpeza para a ISO ficar menor
apt-get clean
rm -rf /usr/share/doc/* /usr/share/man/* /usr/share/info/* /var/lib/apt/lists/* || true
find /usr/share/locale -mindepth 1 -maxdepth 1 ! -name 'pt*' ! -name 'en*' ! -name 'locale.alias' -exec rm -rf {} + 2>/dev/null || true
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/lightdm/lightdm.conf.d'
cat > 'config/includes.chroot/etc/lightdm/lightdm.conf.d/50-nimbus.conf' <<'NIMBUS_EOF'
[Seat:*]
autologin-user=nimbus
autologin-user-timeout=0
autologin-session=openbox
user-session=openbox
greeter-session=lightdm-gtk-greeter
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/skel/.config/gtk-3.0'
cat > 'config/includes.chroot/etc/skel/.config/gtk-3.0/settings.ini' <<'NIMBUS_EOF'
[Settings]
gtk-theme-name=Arc-Dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Inter 10
gtk-cursor-theme-name=DMZ-White
gtk-application-prefer-dark-theme=1
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/skel/.config/openbox'
cat > 'config/includes.chroot/etc/skel/.config/openbox/autostart' <<'NIMBUS_EOF'
xsetroot -solid "#1E2A3A" &
picom --backend xrender --no-fading-openclose -b &
tint2 &
nm-applet &
lxpolkit &
pcmanfm --desktop-off &
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/skel/.config/openbox'
cat > 'config/includes.chroot/etc/skel/.config/openbox/menu.xml' <<'NIMBUS_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_menu xmlns="http://openbox.org/3.4/menu">
  <menu id="root-menu" label="Nimbus">
    <item label="Navegador (Firefox)">
      <action name="Execute"><command>firefox-esr</command></action>
    </item>
    <item label="Arquivos">
      <action name="Execute"><command>pcmanfm</command></action>
    </item>
    <item label="Terminal">
      <action name="Execute"><command>xfce4-terminal</command></action>
    </item>
    <item label="Editor de texto">
      <action name="Execute"><command>mousepad</command></action>
    </item>
    <separator/>
    <item label="Volume">
      <action name="Execute"><command>pavucontrol</command></action>
    </item>
    <item label="Aparencia">
      <action name="Execute"><command>lxappearance</command></action>
    </item>
    <item label="Janelas (Openbox)">
      <action name="Execute"><command>obconf</command></action>
    </item>
    <separator/>
    <item label="Sair">
      <action name="Exit"><prompt>yes</prompt></action>
    </item>
    <item label="Reiniciar">
      <action name="Execute"><command>systemctl reboot</command></action>
    </item>
    <item label="Desligar">
      <action name="Execute"><command>systemctl poweroff</command></action>
    </item>
  </menu>
</openbox_menu>
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/skel/.config/openbox'
cat > 'config/includes.chroot/etc/skel/.config/openbox/rc.xml' <<'NIMBUS_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/3.4/rc">
  <resistance>
    <strength>10</strength>
    <screen_edge_strength>20</screen_edge_strength>
  </resistance>
  <focus>
    <focusNew>yes</focusNew>
    <followMouse>no</followMouse>
    <raiseOnFocus>no</raiseOnFocus>
    <focusLast>yes</focusLast>
    <underMouse>no</underMouse>
    <focusDelay>200</focusDelay>
    <raiseDelay>0</raiseDelay>
  </focus>
  <placement>
    <policy>Smart</policy>
    <center>yes</center>
  </placement>
  <theme>
    <name>Arc-Dark</name>
    <titleLayout>LIMC</titleLayout>
    <keepBorder>yes</keepBorder>
    <animateIconify>no</animateIconify>
    <font place="ActiveWindow"><name>Inter</name><size>10</size><weight>Normal</weight><slant>Normal</slant></font>
    <font place="InactiveWindow"><name>Inter</name><size>10</size><weight>Normal</weight><slant>Normal</slant></font>
    <font place="MenuHeader"><name>Inter</name><size>10</size><weight>Normal</weight><slant>Normal</slant></font>
    <font place="MenuItem"><name>Inter</name><size>10</size><weight>Normal</weight><slant>Normal</slant></font>
    <font place="OnScreenDisplay"><name>Inter</name><size>10</size><weight>Normal</weight><slant>Normal</slant></font>
  </theme>
  <desktops>
    <number>2</number>
    <firstdesk>1</firstdesk>
    <names><name>1</name><name>2</name></names>
    <popupTime>500</popupTime>
  </desktops>
  <keyboard>
    <chainQuitKey>C-g</chainQuitKey>
    <keybind key="A-F4"><action name="Close"/></keybind>
    <keybind key="A-Tab"><action name="NextWindow"><finalactions><action name="Focus"/><action name="Raise"/><action name="Unshade"/></finalactions></action></keybind>
    <keybind key="A-S-Tab"><action name="PreviousWindow"><finalactions><action name="Focus"/><action name="Raise"/><action name="Unshade"/></finalactions></action></keybind>
    <keybind key="W-d"><action name="ToggleShowDesktop"/></keybind>
    <keybind key="W-Up"><action name="ToggleMaximize"/></keybind>
    <keybind key="W-Down"><action name="Iconify"/></keybind>
    <keybind key="W-Left"><action name="UnmaximizeFull"/><action name="MaximizeVert"/><action name="MoveResizeTo"><x>0</x><width>50%</width></action></keybind>
    <keybind key="W-Right"><action name="UnmaximizeFull"/><action name="MaximizeVert"/><action name="MoveResizeTo"><x>-0</x><width>50%</width></action></keybind>
    <keybind key="W-e"><action name="Execute"><command>pcmanfm</command></action></keybind>
    <keybind key="W-t"><action name="Execute"><command>xfce4-terminal</command></action></keybind>
    <keybind key="W-b"><action name="Execute"><command>firefox-esr</command></action></keybind>
    <keybind key="W-space"><action name="ShowMenu"><menu>root-menu</menu></action></keybind>
    <keybind key="C-A-Left"><action name="GoToDesktop"><to>left</to></action></keybind>
    <keybind key="C-A-Right"><action name="GoToDesktop"><to>right</to></action></keybind>
  </keyboard>
  <mouse>
    <dragThreshold>8</dragThreshold>
    <doubleClickTime>400</doubleClickTime>
    <context name="Frame">
      <mousebind button="A-Left" action="Press"><action name="Focus"/><action name="Raise"/></mousebind>
      <mousebind button="A-Left" action="Drag"><action name="Move"/></mousebind>
      <mousebind button="A-Right" action="Press"><action name="Focus"/><action name="Raise"/></mousebind>
      <mousebind button="A-Right" action="Drag"><action name="Resize"/></mousebind>
    </context>
    <context name="Titlebar">
      <mousebind button="Left" action="Press"><action name="Focus"/><action name="Raise"/></mousebind>
      <mousebind button="Left" action="Drag"><action name="Move"/></mousebind>
      <mousebind button="Left" action="DoubleClick"><action name="ToggleMaximize"/></mousebind>
    </context>
    <context name="Top"><mousebind button="Left" action="Drag"><action name="Resize"><edge>top</edge></action></mousebind></context>
    <context name="Bottom"><mousebind button="Left" action="Drag"><action name="Resize"><edge>bottom</edge></action></mousebind></context>
    <context name="Left"><mousebind button="Left" action="Drag"><action name="Resize"><edge>left</edge></action></mousebind></context>
    <context name="Right"><mousebind button="Left" action="Drag"><action name="Resize"><edge>right</edge></action></mousebind></context>
    <context name="TLCorner"><mousebind button="Left" action="Drag"><action name="Resize"/></mousebind></context>
    <context name="TRCorner"><mousebind button="Left" action="Drag"><action name="Resize"/></mousebind></context>
    <context name="BLCorner"><mousebind button="Left" action="Drag"><action name="Resize"/></mousebind></context>
    <context name="BRCorner"><mousebind button="Left" action="Drag"><action name="Resize"/></mousebind></context>
    <context name="Client">
      <mousebind button="Left" action="Press"><action name="Focus"/><action name="Raise"/></mousebind>
    </context>
    <context name="Icon">
      <mousebind button="Left" action="Press"><action name="Focus"/><action name="Raise"/><action name="ShowMenu"><menu>client-menu</menu></action></mousebind>
    </context>
    <context name="AllDesktops"><mousebind button="Left" action="Click"><action name="ToggleOmnipresent"/></mousebind></context>
    <context name="Shade"><mousebind button="Left" action="Click"><action name="ToggleShade"/></mousebind></context>
    <context name="Iconify"><mousebind button="Left" action="Click"><action name="Iconify"/></mousebind></context>
    <context name="Maximize"><mousebind button="Left" action="Click"><action name="ToggleMaximize"/></mousebind></context>
    <context name="Close"><mousebind button="Left" action="Click"><action name="Close"/></mousebind></context>
    <context name="Desktop">
      <mousebind button="Right" action="Press"><action name="ShowMenu"><menu>root-menu</menu></action></mousebind>
      <mousebind button="Left" action="Press"><action name="Focus"/></mousebind>
    </context>
  </mouse>
  <menu>
    <file>menu.xml</file>
    <hideDelay>200</hideDelay>
    <middle>no</middle>
    <submenuShowDelay>100</submenuShowDelay>
    <submenuHideDelay>400</submenuHideDelay>
    <showIcons>yes</showIcons>
    <manageDesktops>no</manageDesktops>
  </menu>
</openbox_config>
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/skel/.config/tint2'
cat > 'config/includes.chroot/etc/skel/.config/tint2/tint2rc' <<'NIMBUS_EOF'
# Painel do Nimbus Linux (tint2)

# Fundos: 1 = painel, 2 = botao de tarefa, 3 = botao ativo
rounded = 0
border_width = 0
background_color = #151C27 100
border_color = #2E3B52 100

rounded = 6
border_width = 0
background_color = #26344A 100
border_color = #26344A 100

rounded = 6
border_width = 0
background_color = #2F6FB8 100
border_color = #2F6FB8 100

# Painel
panel_items = LTSC
panel_size = 100% 32
panel_margin = 0 0
panel_padding = 6 3 6
panel_background_id = 1
wm_menu = 1
panel_dock = 0
panel_position = bottom center horizontal
panel_layer = top
strut_policy = follow_size
panel_monitor = all

# Lancadores
launcher_padding = 4 2 6
launcher_background_id = 0
launcher_icon_size = 22
launcher_icon_asb = 100 0 0
launcher_icon_theme = Papirus-Dark
launcher_item_app = /usr/share/applications/firefox-esr.desktop
launcher_item_app = /usr/share/applications/pcmanfm.desktop
launcher_item_app = /usr/share/applications/xfce4-terminal.desktop

# Barra de tarefas
taskbar_mode = single_desktop
taskbar_padding = 2 0 4
taskbar_background_id = 0
taskbar_active_background_id = 0
task_icon = 1
task_text = 1
task_centered = 0
task_maximum_size = 160 26
task_padding = 8 3 6
task_font = Inter 10
task_font_color = #DCE6F5 100
task_active_font_color = #FFFFFF 100
task_background_id = 2
task_active_background_id = 3
task_icon_asb = 100 0 0

# Bandeja do sistema (Wi-Fi, volume)
systray_padding = 6 2 6
systray_background_id = 0
systray_sort = ascending
systray_icon_size = 18
systray_icon_asb = 100 0 0

# Relogio
time1_format = %H:%M
time1_font = Inter 10
clock_font_color = #DCE6F5 100
clock_padding = 8 0
clock_background_id = 0
clock_lclick_command =
NIMBUS_EOF
mkdir -p 'config/includes.chroot/etc/skel'
cat > 'config/includes.chroot/etc/skel/.gtkrc-2.0' <<'NIMBUS_EOF'
gtk-theme-name="Arc-Dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Inter 10"
gtk-cursor-theme-name="DMZ-White"
NIMBUS_EOF
mkdir -p 'config/package-lists'
cat > 'config/package-lists/nimbus.list.chroot' <<'NIMBUS_EOF'
# Sistema base live
live-boot
live-config
live-config-systemd
systemd-sysv
sudo
locales
console-setup
keyboard-configuration

# Video e entrada (X11 enxuto)
xserver-xorg-core
xserver-xorg-input-libinput
xserver-xorg-video-fbdev
xserver-xorg-video-vesa
xinit
x11-xserver-utils
x11-utils

# Gerenciador de janelas e visual
openbox
obconf
tint2
picom
lxappearance
arc-theme
papirus-icon-theme
fonts-inter
fonts-dejavu-core
dmz-cursor-theme

# Login
lightdm
lightdm-gtk-greeter

# Aplicativos essenciais
firefox-esr
firefox-esr-l10n-pt-br
pcmanfm
xfce4-terminal
mousepad

# Rede
network-manager
network-manager-gnome
wpasupplicant
wireless-tools
rfkill

# Audio
pipewire
pipewire-pulse
wireplumber
pavucontrol

# Utilitarios de sistema
lxpolkit
gvfs
gvfs-backends
udisks2
xdg-utils
xdg-user-dirs
dbus-x11
htop

# Firmware e drivers (Wi-Fi, video, audio, Bluetooth)
firmware-linux
firmware-linux-nonfree
firmware-misc-nonfree
firmware-iwlwifi
firmware-realtek
firmware-atheros
firmware-brcm80211
firmware-amd-graphics
intel-microcode
amd64-microcode
NIMBUS_EOF
chmod +x config/hooks/live/0100-nimbus.hook.chroot

# ---- 2. Gera a ISO ----
apt-get update
apt-get install -y live-build debootstrap debian-archive-keyring \
    squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools isolinux syslinux-common


lb clean --purge || true

lb config \
    --distribution trixie \
    --architectures amd64 \
    --binary-images iso-hybrid \
    --debian-installer none \
    --archive-areas "main contrib non-free non-free-firmware" \
    --apt-recommends false \
    --apt-indices false \
    --memtest none \
    --iso-application "Nimbus Linux" \
    --iso-volume "NIMBUS" \
    --iso-publisher "Nimbus Linux" \
    --bootappend-live "boot=live components quiet splash username=nimbus hostname=nimbus locales=pt_BR.UTF-8 keyboard-layouts=br timezone=America/Sao_Paulo"

lb build 2>&1 | tee build.log

ISO=$(ls -1 *.iso 2>/dev/null | head -n1)
if [ -n "$ISO" ]; then
    mv "$ISO" nimbus-linux-fase1.iso
    echo ""
    echo "Pronto: nimbus-linux-fase1.iso ($(du -h nimbus-linux-fase1.iso | cut -f1))"
else
    echo "A ISO nao foi gerada. Veja build.log e me mande as ultimas linhas."
    exit 1
fi
