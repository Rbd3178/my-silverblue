#!/usr/bin/env bash
set -oue pipefail

# 1. Определяем точную версию ядра внутри собираемого образа
KERNEL_VERSION=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | head -n 1)

# 2. Клонируем и компилируем it87 под это ядро
git clone --depth=1 https://github.com /tmp/it87
cd /tmp/it87
make KERNEL_RELEASE="${KERNEL_VERSION}"

# 3. Устанавливаем модуль в /usr/lib/modules/.../extra и обновляем зависимости ядра
install -D -m 0644 it87.ko "/usr/lib/modules/${KERNEL_VERSION}/extra/it87.ko"
depmod -a "${KERNEL_VERSION}"

# 4. Скачиваем и устанавливаем последний Happ.linux.x64.rpm с GitHub
HAPP_RPM_URL=$(curl -sL https://github.com \
  | grep -oE 'https://[^"]+Happ\.linux\.x64\.rpm' \
  | head -n 1)

curl -fLsS "${HAPP_RPM_URL}" -o /tmp/happ.rpm
dnf5 install -y /tmp/happ.rpm

# 5. Удаляем временные файлы и инструменты сборки, чтобы не раздувать образ
rm -rf /tmp/it87 /tmp/happ.rpm
dnf5 remove -y kernel-devel gcc make git
dnf5 clean all
