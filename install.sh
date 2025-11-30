#!/bin/bash

echo "Начинаем установку..."

# Создаем папку для логов
mkdir -p logs

# Проверяем существование config.ini
if [ ! -f "config.ini" ]; then
    echo "Файл config.ini не найден. Создаем базовый конфиг..."
    cat > config.ini <<EOF
# Конфигурация мониторинга
APP_URL="http://localhost:5000"
CHECK_INTERVAL=30
LOG_FILE="logs/monitor.log"
EOF
    echo "Создан config.ini. Отредактируйте его при необходимости."
fi

# Проверяем существование monitor.sh
if [ ! -f "monitor.sh" ]; then
    echo "Ошибка: monitor.sh не найден в текущей директории!"
    exit 1
fi

# Делаем monitor.sh исполняемым
chmod +x monitor.sh

# Настройка автозапуска через systemd (Linux)
if command -v systemctl >/dev/null 2>&1; then
    echo "⚙️ Настраиваем автозапуск через systemd..."

    CURRENT_DIR=$(pwd)
    USER=$(whoami)

    # Создаем service файл
    cat > /tmp/web-monitoring.service <<EOF
[Unit]
Description=Web Monitoring Service
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$CURRENT_DIR
ExecStart=$CURRENT_DIR/monitor.sh
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

    sudo mv /tmp/web-monitoring.service /etc/systemd/system/web-monitoring.service
    sudo systemctl daemon-reload
    sudo systemctl enable web-monitoring.service
    sudo systemctl restart web-monitoring.service

    # Проверяем статус
    echo "Статус службы:"
    sudo systemctl status web-monitoring.service --no-pager
    
    echo "Автозапуск настроен. Служба запущена."
else
    echo "Systemd не найден. Автозапуск не настроен."
    echo "Для ручного запуска: ./monitor.sh"
fi

echo "Установка завершена!"
echo "Логи приложения: logs/monitor.log"
echo "Логи systemd: journalctl -u web-monitoring.service -f"