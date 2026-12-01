#!/bin/bash
# simple_check.sh - 간단한 서버 점검 스크립트 (sudo 없이 실행 가능)
# 사용법: ./simple_check.sh

DISK_WARN=80   # 디스크 사용률이 이 값(%) 이상이면 경고

echo "===== 서버 점검: $(date '+%Y-%m-%d %H:%M:%S') ====="

# 1. 기본 정보
echo
echo "[1] 기본 정보"
echo "  호스트명 : $(hostname)"
echo "  OS       : $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
echo "  커널     : $(uname -r)"
echo "  가동시간 : $(uptime -p)"

# 2. CPU 부하 (load average 1분값을 코어 수와 비교)
echo
echo "[2] CPU"
cores=$(nproc)
load1=$(cut -d' ' -f1 /proc/loadavg)
echo "  코어 수 : $cores / 1분 평균 부하 : $load1"
# bash는 소수 비교가 안 되므로 awk로 비교
if awk "BEGIN {exit !($load1 > $cores)}"; then
    echo "  [WARN] 부하가 코어 수보다 높아요"
else
    echo "  [OK]   부하 정상"
fi

# 3. 메모리 (free -m 의 2번째 줄: Mem)
echo
echo "[3] 메모리"
free -m | awk 'NR==2 {printf "  전체 %dMB / 사용가능 %dMB (사용률 %d%%)\n", $2, $7, ($2-$7)*100/$2}'

# 4. 디스크 (실제 디스크만: tmpfs 등 제외)
echo
echo "[4] 디스크 (경고 기준 ${DISK_WARN}%)"
df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay | tail -n +2 | while read -r dev size used avail pct mnt; do
    num=${pct%\%}   # "45%" -> "45"
    if [ "$num" -ge "$DISK_WARN" ]; then
        echo "  [WARN] $mnt  $pct 사용 ($used / $size)"
    else
        echo "  [OK]   $mnt  $pct 사용 ($used / $size)"
    fi
done

# 5. 로그인한 사용자
echo
echo "[5] 로그인 사용자"
users_now=$(who)
if [ -z "$users_now" ]; then
    echo "  (없음)"
else
    echo "$users_now" | sed 's/^/  /'
fi

# 6. 실패한 서비스
echo
echo "[6] 실패한 서비스"
failed=$(systemctl --failed --no-legend --plain | awk '{print $1}')
if [ -z "$failed" ]; then
    echo "  [OK]   실패한 서비스 없음"
else
    echo "$failed" | sed 's/^/  [WARN] /'
fi

echo
echo "===== 점검 끝 ====="
