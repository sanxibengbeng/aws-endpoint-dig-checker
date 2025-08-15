# AWS域名DNS记录检查工具

这个工具集用于检查AWS服务域名的DNS记录类型，验证它们是直接返回A记录还是使用CNAME记录。

## 脚本说明

### 1. check_aws_domains.sh - 完整检查脚本
全面检查所有常见AWS服务域名的DNS记录类型。

**功能：**
- 检查区域性服务端点（SNS、SSM、CloudWatch等）
- 检查SQS队列端点（旧格式和新格式）
- 检查S3端点（全球和区域端点）
- 彩色输出，易于识别结果

**使用方法：**
```bash
./check_aws_domains.sh
```

### 2. quick_check.sh - 快速检查脚本
用于快速检查特定域名的DNS记录类型。

**使用方法：**
```bash
# 检查单个域名
./quick_check.sh sns.us-east-1.amazonaws.com

# 检查多个域名
./quick_check.sh s3.amazonaws.com sqs.us-east-1.amazonaws.com

# 使用通配符检查多个区域
./quick_check.sh "sns.*.amazonaws.com"
./quick_check.sh "ssm.*.amazonaws.com"
```

## 输出说明

- ✓ **绿色** - 直接A记录（区域性服务的预期行为）
- → **黄色** - CNAME记录（如S3等服务）
- ✗ **红色** - 无法解析（域名不存在或网络问题）

## 检查结果总结

根据实际测试结果：

### 直接A记录的服务（符合预期）
- `sns.*.amazonaws.com` - SNS服务
- `ssm.*.amazonaws.com` - Systems Manager
- `ssmmessages.*.amazonaws.com` - SSM Messages
- `monitoring.*.amazonaws.com` - CloudWatch
- `ec2messages.*.amazonaws.com` - EC2 Messages
- `dynamodb.*.amazonaws.com` - DynamoDB
- `elasticache.*.amazonaws.com` - ElastiCache
- `elasticloadbalancing.*.amazonaws.com` - ELB
- `wafv2.*.amazonaws.com` - WAF v2
- `waf-regional.*.amazonaws.com` - WAF Regional
- `pi.*.amazonaws.com` - Performance Insights
- `sqs.*.amazonaws.com` - 现代SQS端点

### CNAME记录的服务
- `*.s3.amazonaws.com` - S3存储桶域名（指向区域性端点）
- `ap-southeast-1.queue.amazonaws.com` - 部分旧SQS端点

### 特殊情况
- `s3.amazonaws.com` 和 `s3.*.amazonaws.com` - 现在直接返回A记录
- 部分旧格式的SQS端点可能不存在或已迁移

## 依赖要求

- `dig` 命令（通常预装在macOS和Linux系统中）
- Bash shell

## 注意事项

1. DNS记录可能会随时间变化，建议定期重新检查
2. 某些域名可能因为网络或DNS配置问题无法解析
3. IP地址会动态变化，这是AWS负载均衡的正常行为
4. 脚本会检查多个常用AWS区域，可根据需要修改区域列表
