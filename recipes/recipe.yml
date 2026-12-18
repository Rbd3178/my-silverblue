# yaml-language-server: $schema=https://blue-build.org
name: my-silverblue
description: Custom Fedora Silverblue with NVIDIA, CoolerControl, it87, CRT EDID, Canon MF3010 and Happ
base-image: ghcr.io/ublue-os/silverblue-nvidia
image-version: latest

modules:
  # Копирует файлы из files/system/* в корень образа (/etc/firmware, /etc/modules-load.d, /usr/local/bin)
  - type: files
    files:
      - source: system
        destination: /

  # Вшивает параметры ядра для ЭЛТ-монитора и чипа материнской платы ASUS
  - type: kargs
    arch: x86_64
    kargs:
      - drm.edid_firmware=HDMI-A-1:edid/samsung-959nf.bin
      - it87.ignore_resource_conflict=1

  # Подключает COPR для CoolerControl, ставит нужные пакеты и удаляет системный Firefox
  - type: dnf
    repos:
      copr:
        - codifryed/CoolerControl
      cleanup: true
    install:
      packages:
        - coolercontrol
        - lm_sensors
        - colord
        - python3-gobject
        - kernel-devel
        - gcc
        - make
        - git
    remove:
      packages:
        - firefox
        - firefox-langpacks

  # Запускает компиляцию it87, установку Happ Desktop, драйвера Canon и настройку gnome-gamma-tool
  - type: script
    scripts:
      - build-custom.sh

  # Включает системный демон CoolerControl при загрузке ОС
  - type: systemd
    system:
      enabled:
        - coolercontrold.service

  # Автоматически ставит Flatpak-пакеты (Яндекс Браузер, Bottles и обе ветки VA-API для NVIDIA)
  - type: default-flatpaks
    notify: true
    system:
      repo-url: https://flathub.org
      repo-name: flathub
      install:
        - ru.yandex.Browser
        - com.usebottles.bottles
        - org.freedesktop.Platform.VAAPI.nvidia/x86_64/25.08
        - org.freedesktop.Platform.VAAPI.nvidia/x86_64/26.08
