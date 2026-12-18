#!/usr/bin/env bash
set -oue pipefail

GH="github.com"
API="https://github.com"

# 1. Определяем точную версию ядра внутри собираемого образа
KERNEL_VERSION=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | head -n 1)

# 2. Клонируем и компилируем it87 под это ядро
git clone --depth=1 "https://${GH}/frankcrawford/it87.git" /tmp/it87
make -C /tmp/it87 KERNEL_RELEASE="${KERNEL_VERSION}"

# 3. Устанавливаем модуль в /usr/lib/modules/.../extra и обновляем зависимости ядра
install -D -m 0644 /tmp/it87/it87.ko "/usr/lib/modules/${KERNEL_VERSION}/extra/it87.ko"
depmod -a "${KERNEL_VERSION}"

# 4. Скачиваем и устанавливаем последний Happ.linux.x64.rpm с GitHub
HAPP_RPM_URL=$(curl -sL "https://${API}/repos/Happ-proxy/happ-desktop/releases/latest" \
  | grep -oE 'https://[^"]+Happ\.linux\.x64\.rpm' \
  | head -n 1)

curl -fLsS "${HAPP_RPM_URL}" -o /tmp/happ.rpm
dnf5 install -y /tmp/happ.rpm

# 5. Устанавливаем драйвер принтера Canon MF3010 из репозитория
dnf5 install -y /tmp/files/rpms/cnrdrvcups-ufr2-uk.x86_64.rpm

# 6. Делаем gnome-gamma-tool исполняемым
chmod +x /usr/bin/gnome-gamma-tool

# 7. Удаляем временные файлы и инструменты сборки
rm -rf /tmp/it87 /tmp/happ.rpm
dnf5 remove -y kernel-devel gcc make git
dnf5 clean all
