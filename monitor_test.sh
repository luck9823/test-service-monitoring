#!/bin/bash

# Конфигурация
SERVICE_NAME="test"
API_URL="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
STATE_FILE="/tmp/test_monitor.state"
TIMEOUT=10

# Функция логирования
log_message() {
    local message="$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $message" | tee -a "$LOG_FILE"
}

# Проверка доступности API
check_api() {
    local http_code
    http_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "$API_URL" 2>/dev/null)
    
    if [ "$http_code" -eq 200 ]; then
        log_message "OK: API доступен (HTTP $http_code)"
        return 0
    else
        log_message "WARNING: API недоступен. HTTP код: $http_code"
        return 1
    fi
}

# Получить время запуска сервиса
get_service_start_time() {
    systemctl show "$SERVICE_NAME" --property=ActiveEnterTimestamp --value
}

# Получить PID процесса
get_service_pid() {
    systemctl show "$SERVICE_NAME" --property=MainPID --value
}

# Проверка статуса сервиса
check_service_status() {
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        return 0
    else
        log_message "ERROR: Сервис $SERVICE_NAME не запущен!"
        return 1
    fi
}

# Обнаружение перезапуска
check_restart() {
    local current_start_time
    current_start_time=$(get_service_start_time)
    
    if [ ! -f "$STATE_FILE" ]; then
        echo "$current_start_time" > "$STATE_FILE"
        log_message "INFO: Инициализация мониторинга"
        return 0
    fi
    
    local previous_start_time
    previous_start_time=$(cat "$STATE_FILE")
    
    if [ "$current_start_time" != "$previous_start_time" ]; then
        local current_pid
        current_pid=$(get_service_pid)
        log_message "ALERT: Сервис $SERVICE_NAME был перезапущен! PID: $current_pid"
        echo "$current_start_time" > "$STATE_FILE"
        return 1
    fi
    
    return 0
}

# Основная логика
main() {
    log_message "INFO: Проверка сервиса $SERVICE_NAME"
    
    # Проверяем статус
    if check_service_status; then
        check_restart
    fi
    
    # Проверяем API
    check_api
}

# Запуск
main
