#!/bin/bash

# 快速检查AWS域名DNS记录类型
# 用法: ./quick_check.sh <domain1> [domain2] [domain3] ...

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查单个域名的函数
check_domain() {
    local domain=$1
    
    echo -e "${BLUE}检查: ${domain}${NC}"
    
    # 检查A记录
    a_records=$(dig +short A "$domain" 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$')
    
    # 检查CNAME记录
    cname_records=$(dig +short CNAME "$domain" 2>/dev/null)
    
    if [ -n "$a_records" ] && [ -z "$cname_records" ]; then
        echo -e "  ${GREEN}✓ 直接A记录${NC}"
        echo "    IP: $(echo "$a_records" | head -3 | tr '\n' ' ')"
        [ $(echo "$a_records" | wc -l) -gt 3 ] && echo "    ... (共$(echo "$a_records" | wc -l)个IP)"
    elif [ -n "$cname_records" ]; then
        echo -e "  ${YELLOW}→ CNAME记录${NC}"
        echo "    指向: $cname_records"
        final_ips=$(dig +short "$domain" 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -3)
        [ -n "$final_ips" ] && echo "    最终IP: $(echo "$final_ips" | tr '\n' ' ')"
    else
        echo -e "  ${RED}✗ 无法解析${NC}"
    fi
    echo
}

# 主程序
if [ $# -eq 0 ]; then
    echo "用法: $0 <domain1> [domain2] [domain3] ..."
    echo
    echo "示例:"
    echo "  $0 sns.us-east-1.amazonaws.com"
    echo "  $0 s3.amazonaws.com sqs.us-east-1.amazonaws.com"
    echo "  $0 sns.*.amazonaws.com  # 将检查多个区域"
    exit 1
fi

echo "=== AWS域名DNS快速检查 ==="
echo "时间: $(date)"
echo

# 处理通配符域名
for arg in "$@"; do
    if [[ "$arg" == *"*"* ]]; then
        # 处理通配符，替换为常用区域
        regions=("us-east-1" "us-west-2" "eu-west-1" "ap-southeast-1" "ap-northeast-1")
        for region in "${regions[@]}"; do
            domain="${arg/\*/$region}"
            check_domain "$domain"
        done
    else
        check_domain "$arg"
    fi
done

echo "检查完成！"
