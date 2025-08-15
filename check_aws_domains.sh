#!/bin/bash

# AWS域名DNS记录检查脚本
# 检查各种AWS服务域名是否直接返回A记录或使用CNAME

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 常用AWS区域列表
regions=(
    "us-east-1"
    "us-west-2" 
    "eu-west-1"
    "ap-southeast-1"
    "ap-northeast-1"
)

# 检查单个域名的函数
check_domain() {
    local domain=$1
    local service_type=$2
    
    echo -e "${BLUE}检查域名: ${domain}${NC}"
    
    # 先检查是否存在A记录
    a_records=$(dig +short A "$domain" 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$')
    
    # 检查是否存在CNAME记录
    cname_records=$(dig +short CNAME "$domain" 2>/dev/null)
    
    if [ -n "$a_records" ] && [ -z "$cname_records" ]; then
        echo -e "  ${GREEN}✓ 直接A记录${NC}"
        echo "    IP地址: $a_records"
    elif [ -n "$cname_records" ]; then
        echo -e "  ${YELLOW}→ CNAME记录${NC}"
        echo "    指向: $cname_records"
        # 检查CNAME指向的最终A记录
        final_ips=$(dig +short "$domain" 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$')
        if [ -n "$final_ips" ]; then
            echo "    最终IP: $final_ips"
        fi
    else
        echo -e "  ${RED}✗ 无法解析或无记录${NC}"
    fi
    echo
}

echo "=== AWS域名DNS记录检查 ==="
echo "检查时间: $(date)"
echo

# 1. 检查区域性服务端点（预期直接A记录）
echo -e "${BLUE}=== 区域性服务端点（预期直接A记录） ===${NC}"
services=(
    "sns"
    "ssm" 
    "ssmmessages"
    "monitoring"
    "ec2messages"
    "dynamodb"
    "elasticache"
    "elasticloadbalancing"
    "wafv2"
    "waf-regional"
    "pi"
)

for service in "${services[@]}"; do
    echo -e "${YELLOW}--- $service 服务 ---${NC}"
    for region in "${regions[@]}"; do
        domain="${service}.${region}.amazonaws.com"
        check_domain "$domain" "regional"
    done
done

# 2. 检查SQS队列端点
echo -e "${BLUE}=== SQS队列端点 ===${NC}"
echo -e "${YELLOW}--- 旧格式队列端点 ---${NC}"
for region in "${regions[@]}"; do
    domain="${region}.queue.amazonaws.com"
    check_domain "$domain" "sqs-old"
done

echo -e "${YELLOW}--- 现代SQS端点 ---${NC}"
for region in "${regions[@]}"; do
    domain="sqs.${region}.amazonaws.com"
    check_domain "$domain" "sqs-new"
done

# 3. 检查S3端点
echo -e "${BLUE}=== S3端点 ===${NC}"
echo -e "${YELLOW}--- 全球S3端点 ---${NC}"
check_domain "s3.amazonaws.com" "s3-global"

echo -e "${YELLOW}--- 区域S3端点 ---${NC}"
for region in "${regions[@]}"; do
    domain="s3.${region}.amazonaws.com"
    check_domain "$domain" "s3-regional"
done

# 4. 生成统计报告
echo -e "${BLUE}=== 检查完成 ===${NC}"
echo "脚本执行完毕，请查看上述结果。"
echo
echo "说明："
echo "  ✓ 绿色 - 直接A记录（符合预期的区域性服务）"
echo "  → 黄色 - CNAME记录（如S3等服务）"
echo "  ✗ 红色 - 无法解析（可能域名不存在或网络问题）"
