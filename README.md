# AWS VPC and EC2 with Terraform

Triển khai VPC một AZ gồm public/private subnet, Internet Gateway, NAT Gateway, route tables, default security group và hai EC2. Mã nguồn dùng module độc lập: `modules/vpc` và `modules/ec2`.

## Kiến trúc

`Internet -> IGW -> Public subnet (public EC2) -> SSH -> Private subnet (private EC2)`

Private EC2 đi Internet theo chiều ra ngoài qua NAT Gateway và không có public IP. Public EC2 chỉ chấp nhận SSH từ `allowed_ssh_cidr`; private EC2 chỉ chấp nhận SSH với nguồn là security group của public EC2. Default security group không mở inbound. Cả hai máy bắt buộc IMDSv2 và mã hóa EBS root volume.

> NAT Gateway và Elastic IP phát sinh chi phí theo giờ. Hãy hủy tài nguyên sau khi thực hành.

## Điều kiện

- Terraform >= 1.6
- AWS CLI đã đăng nhập và có quyền tạo VPC, EC2, EIP, NAT Gateway, Security Group.
- EC2 key pair có sẵn nếu muốn SSH bằng key. Không đặt private key trong repository.

## Chạy

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
# Sửa allowed_ssh_cidr thành IP công cộng hiện tại của bạn, ví dụ x.x.x.x/32
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Sau khi hoàn tất, lấy IP public và SSH vào bastion/public EC2:

```powershell
terraform output public_instance_public_ip
ssh -i /path/to/key.pem ec2-user@<public-ip>
```

Từ public EC2, SSH tới private EC2 bằng private IP/key phù hợp. Khi kết thúc:

```powershell
terraform destroy
```

## Kiểm thử

Các test dùng `mock_provider`; lệnh test có pha apply mô phỏng nhưng không tạo tài nguyên AWS hay phát sinh chi phí:

```powershell
terraform test
terraform -chdir=modules/vpc test
terraform -chdir=modules/ec2 test
```

Test gốc kiểm tra wiring public/private EC2; từng module có test riêng kiểm tra route IGW/NAT và security group/IMDSv2. Ngoài ra `terraform validate` kiểm tra cú pháp và schema provider.

## Ghi chú triển khai thật

- NAT Gateway đơn AZ phù hợp lab. Production nên có subnet/NAT Gateway mỗi AZ để tránh single point of failure.
- `allowed_ssh_cidr` không được là `0.0.0.0/0`; validation sẽ chặn cấu hình này.
- Nên ưu tiên AWS Systems Manager Session Manager thay SSH khi bổ sung IAM instance profile phù hợp.
