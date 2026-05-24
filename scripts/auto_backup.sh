#!/bin/bash

# Mã màu Terminal (BONUS: Thêm màu cho menu)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # Reset màu

BASE_DIR=$(cd "$(dirname "$0")/.." && pwd)
DATA_DIR="$BASE_DIR/data"
BACKUP_DIR="$BASE_DIR/backups"
LOG_FILE="$BASE_DIR/logs/backup.log"

check_internet_connection() {
    echo -e "${BLUE}========= KIỂM TRA KẾT NỐI MẠNG =========${NC}"
    if ping -c 2 -w 2 8.8.8.8 > /dev/null 2>&1; then
        echo -e "${GREEN}=> Kết quả: CÓ INTERNET.${NC}"
    else
        echo -e "${RED}=> Kết quả: KHÔNG CÓ INTERNET.${NC}"
    fi
}

perform_backup_action() {
    echo -e "${BLUE}========= TIẾN TRÌNH SAO LƯU =========${NC}"
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
    fi

    TIMESTAMP=$(date "+%Y%m%d_%H%M%S")
    BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"

    tar -czf "$BACKUP_FILE" -C "$BASE_DIR" data

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}=> HOÀN THÀNH: Sao lưu thành công!${NC}"
        echo "[$(date "+%Y-%m-%d %H:%M:%S")] Backup thanh cong: backup_$TIMESTAMP.tar.gz" >> "$LOG_FILE"
        
        # BONUS: Chỉ giữ lại 5 bản backup mới nhất
        cd "$BACKUP_DIR" && ls -t backup_*.tar.gz 2>/dev/null | tail -n +6 | xargs -I {} rm -- {}
    else
        echo -e "${RED}=> THẤT BẠI: Quá trình nén xảy ra lỗi!${NC}"
        echo "[$(date "+%Y-%m-%d %H:%M:%S")] Backup THAT BAI" >> "$LOG_FILE"
    fi
}

if [ "$1" == "--cron" ]; then
    perform_backup_action
    exit 0
fi

while true; do
    echo -e "${CYAN}=====================================${NC}"
    echo -e "${CYAN}         MENU QUẢN LÝ SAO LƯU        ${NC}"
    echo -e "${CYAN}=====================================${NC}"
    echo -e "  ${YELLOW}1.${NC} Backup dữ liệu"
    echo -e "  ${YELLOW}2.${NC} Xem danh sách backup"
    echo -e "  ${YELLOW}3.${NC} Xem log"
    echo -e "  ${YELLOW}4.${NC} Thoát"
    echo -e "${CYAN}=====================================${NC}"
    read -p "Vui lòng chọn chức năng (1-4): " USER_CHOICE

    case $USER_CHOICE in
        1) clear; check_internet_connection; echo ""; perform_backup_action ;;
        2) clear; echo -e "${BLUE}--- Các file backup hiện có ---${NC}"; ls -lh "$BACKUP_DIR" ;;
        3) clear; echo -e "${BLUE}--- Nội dung lịch sử sao lưu (Log) ---${NC}"; [ -f "$LOG_FILE" ] && cat "$LOG_FILE" || echo "Trống" ;;
        4) echo -e "${GREEN}Tạm biệt!${NC}"; exit 0 ;;
        *) echo -e "${RED}Lựa chọn không hợp lệ!${NC}" ;;
    esac
    echo ""
done
