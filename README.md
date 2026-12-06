# AWS VPC and EC2 with Terraform

Triển khai VPC một AZ gồm public/private subnet, Internet Gateway, NAT Gateway, route tables, default security group và hai EC2. Toàn bộ mã nguồn Terraform nằm trong thư mục `terraform/`, chia thành 5 module độc lập theo từng dịch vụ:
- `terraform/modules/vpc`
- `terraform/modules/nat_gateway`
- `terraform/modules/route_tables`
- `terraform/modules/security_groups`
- `terraform/modules/ec2`

## Kiến trúc

`Internet -> IGW -> Public subnet (public EC2) -> SSH -> Private subnet (private EC2)`

Private EC2 đi Internet theo chiều ra ngoài qua NAT Gateway và không có public IP. Public EC2 chỉ chấp nhận SSH từ `allowed_ssh_cidr`; private EC2 chỉ chấp nhận SSH với nguồn là security group của public EC2. Default security group không mở inbound. Cả hai máy bắt buộc IMDSv2 và mã hóa EBS root volume.

> NAT Gateway và Elastic IP phát sinh chi phí theo giờ. Hãy hủy tài nguyên sau khi thực hành.

## Điều kiện

- Terraform >= 1.10
- AWS CLI đã đăng nhập và có quyền tạo VPC, EC2, EIP, NAT Gateway, Security Group.
- EC2 key pair có sẵn nếu muốn SSH bằng key. Không đặt private key trong repository.

## Chạy

```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Kiểm tra aws_region (mặc định ap-southeast-2) và sửa allowed_ssh_cidr (ví dụ x.x.x.x/32)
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
terraform -chdir=terraform test
terraform -chdir=terraform/modules/vpc test
terraform -chdir=terraform/modules/ec2 test
```

Test gốc kiểm tra wiring public/private EC2; từng module có test riêng kiểm tra route IGW/NAT và security group/IMDSv2. Ngoài ra `terraform validate` kiểm tra cú pháp và schema provider.

## Ghi chú triển khai thật

- NAT Gateway đơn AZ phù hợp lab. Production nên có subnet/NAT Gateway mỗi AZ để tránh single point of failure.
- `allowed_ssh_cidr` phải là CIDR hợp lệ; có thể dùng `0.0.0.0/0` khi kiểm thử nhanh nhưng nên giới hạn về `<IP>/32` trong môi trường thực tế.
- Nên ưu tiên AWS Systems Manager Session Manager thay SSH khi bổ sung IAM instance profile phù hợp.

## Tự động hóa triển khai với GitHub Actions

Workflow tại [.github/workflows/terraform.yml](.github/workflows/terraform.yml) chạy Checkov và Terraform khi push/PR vào `main`; có thể chạy thủ công để `apply` hoặc `destroy`. Terraform state được lưu trên S3 backend đã cấu hình trong `terraform/versions.tf`, dùng chung giữa các lần chạy.

Xem [tài liệu chi tiết quy trình CI/CD](terraform/README.md) để biết trigger, điều kiện apply/destroy, cấu hình secrets, state, kiểm thử và khắc phục lỗi. Hiện workflow dùng AWS access key/secret; nên giới hạn quyền IAM và ưu tiên chuyển sang GitHub OIDC.
