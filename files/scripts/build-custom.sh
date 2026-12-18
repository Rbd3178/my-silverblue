#!/usr/bin/env bash
set -oue pipefail

GH="github.com"

# 1. Определяем точную версию ядра внутри собираемого образа
KERNEL_VERSION=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | head -n 1)

# 2. Ставим kernel-devel строго под версию ядра образа (подключая archive, если ядро уже обновилось в репах)
dnf5 install -y fedora-repos-archive
dnf5 install -y "kernel-devel-${KERNEL_VERSION}"

# 3. Клонируем и компилируем it87 под это ядро
git clone --depth=1 "https://${GH}/frankcrawford/it87.git" /tmp/it87
make -C /tmp/it87 TARGET="${KERNEL_VERSION}"

# 4. Устанавливаем модуль в /usr/lib/modules/.../extra и обновляем зависимости ядра
install -D -m 0644 /tmp/it87/it87.ko "/usr/lib/modules/${KERNEL_VERSION}/extra/it87.ko"
depmod -a "${KERNEL_VERSION}"

# 5. Скачиваем и устанавливаем последний Happ.linux.x64.rpm с GitHub
curl -fLsS "https://${GH}/Happ-proxy/happ-desktop/releases/latest/download/Happ.linux.x64.rpm" -o /tmp/happ.rpm
dnf5 install -y /tmp/happ.rpm

# 6. Устанавливаем драйвер принтера Canon MF3010 из репозитория
dnf5 install -y --setopt=tsflags=noscripts /tmp/files/rpms/cnrdrvcups-ufr2-uk.x86_64.rpm

# 7. Делаем gnome-gamma-tool исполняемым
chmod +x /usr/bin/gnome-gamma-tool

# 8. Удаляем временные файлы и инструменты сборки
rm -rf /tmp/it87 /tmp/happ.rpm
dnf5 remove -y "kernel-devel-${KERNEL_VERSION}" fedora-repos-archive gcc make git
dnf5 clean all
