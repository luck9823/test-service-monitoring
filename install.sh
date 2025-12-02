#!/bin/bash

set -e

echo "=== Установка Test Service Monitoring ==="
echo ""

# Проверка прав root
if [ "$EUID" -ne 0 ]; then 
    echo "Ошибка: Скрипт должен быть запущен с правами root"
    echo "Используйте: sudo ./install.sh"
    exit 1
fi

echo "[1/6] Копирование скрипта мониторинга..."
cp monitor_test.sh /usr/local/bin/
chmod +x /usr/local/bin/monitor_test.sh
echo "✓ Готово"

echo "[2/6] Копирование systemd units..."
cp test-monitor.service /etc/systemd/system/
cp test-monitor.timer /etc/systemd/system/
echo "✓ Готово"

echo "[3/6] Создание лог-файла..."
touch /var/log/monitoring.log
chmod 644 /var/log/monitoring.log
echo "✓ Готово"

echo "[4/6] Перезагрузка systemd..."
systemctl daemon-reload
echo "✓ Готово"

echo "[5/6] Включение таймера..."
systemctl enable test-monitor.timer
echo "✓ Готово"

echo "[6/6] Запуск таймера..."
systemctl start test-monitor.timer
echo "✓ Готово"

echo ""
echo "=== Установка завершена! ==="
echo ""
echo "Полезные команды:"
echo "  systemctl status test-monitor.timer"
echo "  tail -f /var/log/monitoring.log"
echo "  journalctl -u test-monitor.service -f"
