#!/bin/bash

# Подключаем конфигурацию
source config.ini

# Функция логирования
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

# Проверка доступности приложения
check_app() {
    response=$(curl -s -o /dev/null -w "%{http_code}" "$APP_URL")
    
    if [ "$response" -eq 200 ]; then
        log "Приложение доступно. HTTP код: $response"
    else
        log "Приложение недоступно. HTTP код: $response. Пытаюсь перезапустить..."
        restart_app
    fi
}

# Перезапуск приложения
restart_app() {
    # Убиваем предыдущий процесс, если есть
    pkill -f "python.*app.py" >/dev/null 2>&1
    
    # Запускаем заново в фоне
    nohup bash -c 'source venv/bin/activate && python app.py' > /dev/null 2>&1 &
    
    if [ $? -eq 0 ]; then
        log "Приложение успешно перезапущено."
    else
        log "Не удалось перезапустить приложение!"
    fi
}

# Основной цикл
log "Мониторинг запущен. Проверка каждые $CHECK_INTERVAL секунд."

while true; do
    check_app
    sleep "$CHECK_INTERVAL"
done