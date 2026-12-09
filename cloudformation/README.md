# Stack AWS CloudFormation cho bài lab

Phần triển khai CloudFormation này mô phỏng bài lab một AZ trong `terraform/`
và chia tài nguyên thành các nested stack theo cùng ranh giới dịch vụ. Đây là
stack riêng: không nhập, thay thế hoặc quản lý tài nguyên Terraform. Nếu chạy
cả hai cách triển khai, hạ tầng và chi phí sẽ bị nhân đôi.

S3 backend của Terraform trong `terraform/versions.tf` chỉ dành cho Terraform;
các template CloudFormation không tạo hoặc sử dụng bucket lưu state đó.

## Cấu trúc module

| Module | Tài nguyên |
|---|---|
| `modules/vpc` | VPC, Internet Gateway và phần gắn kết, các subnet public/private |
| `modules/nat_gateway` | NAT Gateway và Elastic IP |
| `modules/route_tables` | Route table public/private, default route và liên kết subnet |
| `modules/security_groups` | Security group cho EC2 public và private |
| `modules/ec2` | EC2 public (jump host) và EC2 private |

`template.yaml` là template điều phối gốc. Template truyền ID tài nguyên qua
output/parameter của nested stack và thiết lập thứ tự phụ thuộc khi tạo. Mỗi
module là một template `AWS::CloudFormation::Stack` độc lập; triển khai stack
gốc sẽ tạo hoặc cập nhật đồng thời toàn bộ module.

## Kiến trúc

```text
Internet <-> Internet Gateway <-> Subnet public
                                    |-- EC2 public (SSH từ AllowedSshCidr)
                                    |-- NAT Gateway + EIP
                                             |
                                      Subnet private
                                      |-- EC2 private (không có IPv4 public)
                                      |-- chỉ truy cập outbound qua NAT
```

Hai máy sử dụng AMI public Amazon Linux 2023 x86_64 mới nhất, bắt buộc IMDSv2
và mã hóa EBS root volume. Máy public được gắn địa chỉ IPv4 public. SSH vào máy
public chỉ được phép từ `AllowedSshCidr`; SSH vào máy private chỉ được phép từ
security group của máy public. Security group mặc định do AWS tạo cho VPC được
giữ nguyên; hành vi mặc định từ chối inbound và cho phép outbound tương đương
với cấu hình Terraform.

## Các parameter

| Parameter | Giá trị mặc định | Ý nghĩa |
|---|---|---|
| `ProjectName` | `secure-vpc-lab` | Tiền tố tên project/tài nguyên trong tag |
| `VpcCidr` | `10.0.0.0/16` | Dải IPv4 của VPC |
| `PublicSubnetCidr` | `10.0.1.0/24` | Dải IPv4 của subnet public |
| `PrivateSubnetCidr` | `10.0.2.0/24` | Dải IPv4 của subnet private |
| `AvailabilityZone` | Rỗng | Để trống để chọn AZ khả dụng đầu tiên; nếu không, chỉ định tên AZ |
| `AllowedSshCidr` | Bắt buộc | CIDR quản trị được SSH vào EC2 public; `/0` bị từ chối |
| `KeyName` | Rỗng | Tên key pair EC2 có sẵn (không bắt buộc) |
| `InstanceType` | `t3.micro` | Loại instance cho cả hai máy EC2 |
| `LatestAmiId` | Parameter SSM public AL2023 | AMI Amazon Linux 2023 x86_64 mới nhất |

Địa chỉ `203.0.113.10/32` chỉ là ví dụ tài liệu; khi triển khai thực tế, hãy
thay bằng IP public của bạn với netmask hẹp. Không dùng `0.0.0.0/0`. Nếu
`KeyName` để trống, các máy sẽ được tạo mà không gắn key pair EC2.

## Triển khai tại máy local

Điều kiện cần: AWS CLI đã cấu hình credentials cho account/region đích, quyền
triển khai CloudFormation và EC2/VPC; một bucket S3 private tại
`ap-southeast-2` để chứa artifact của nested template; quyền tải lên/đọc các
artifact đó; và quyền đọc parameter AMI public trong SSM. Nên bật ghi log các
management event của CloudTrail để phục vụ kiểm toán trước khi thao tác stack.

Từ thư mục gốc của repository trong PowerShell, đặt tên bucket artifact rồi
đóng gói các nested template. Lệnh package tải template module lên S3 và ghi
template gốc đã đóng gói vào thư mục tạm bên ngoài repository:

```powershell
$env:CFN_ARTIFACT_BUCKET = "your-private-cloudformation-artifact-bucket"
$packagedTemplate = Join-Path $env:TEMP "secure-vpc-lab-cloudformation-packaged.yaml"

aws cloudformation package `
  --template-file cloudformation/template.yaml `
  --s3-bucket $env:CFN_ARTIFACT_BUCKET `
  --output-template-file $packagedTemplate `
  --region ap-southeast-2

aws cloudformation deploy `
  --template-file $packagedTemplate `
  --stack-name secure-vpc-lab-cloudformation `
  --region ap-southeast-2 `
  --parameter-overrides AllowedSshCidr=YOUR_PUBLIC_IP/32
```

Trước khi triển khai, thay CIDR ví dụ bằng IP public thực tế của bạn.
`aws cloudformation package` tải các nested template local lên S3 và thay các
giá trị `TemplateURL`. Chạy lại cả hai lệnh để cập nhật stack sau khi sửa
template. Các module stack do stack gốc quản lý; hãy cập nhật hoặc xóa stack
gốc, không thao tác trực tiếp trên từng nested stack.

Xem các output:

```powershell
aws cloudformation describe-stacks `
  --stack-name secure-vpc-lab-cloudformation `
  --region ap-southeast-2 `
  --query "Stacks[0].Outputs"
```

Để xóa stack tại máy local, trước tiên xác minh tên stack, account và tài
nguyên:

```powershell
aws cloudformation delete-stack `
  --stack-name secure-vpc-lab-cloudformation `
  --region ap-southeast-2
aws cloudformation wait stack-delete-complete `
  --stack-name secure-vpc-lab-cloudformation `
  --region ap-southeast-2
```

Xóa stack sẽ xóa tài nguyên của stack gốc và các nested stack, bao gồm EC2, NAT
Gateway và EIP. Không xóa stack Terraform hoặc S3 state của Terraform khi thao
tác với stack CloudFormation này. Các template đã đóng gói vẫn còn trong bucket
artifact cho đến khi được dọn riêng; không xóa object đang được stack còn hoạt
động tham chiếu.

## GitHub Actions

Repository không có workflow GitHub Actions riêng cho CloudFormation.
CloudFormation được kiểm tra và triển khai tại máy local theo hướng dẫn trong
tài liệu này; workflow Terraform hiện có không thay đổi và chỉ quản lý tài
nguyên Terraform.

## CodePipeline

Thư mục [`pipeline/`](../pipeline) chứa `template.yaml` là template bootstrap
để khởi tạo toàn bộ tài nguyên CI/CD cho lab này:

- S3 artifact bucket (private, versioning, SSE-S3, block public access)
- CodeCommit repository
- IAM role cho CodeBuild
- IAM role cho CloudFormation deploy
- IAM role cho CodePipeline
- CodeBuild project
- CodePipeline (Source -> Build/Validate -> Deploy)

Thêm `buildspec.yml` và `.taskcat.yml` ở thư mục gốc repository để pipeline
kiểm tra, đóng gói và triển khai template:

1. `cfn-lint` kiểm tra template gốc và tất cả nested template.
2. `cfn-guard` kiểm tra IMDSv2, mã hóa EBS và các quy tắc SSH.
3. Taskcat triển khai template thử (theo cấu hình test), sau đó dọn tài nguyên.
4. `aws cloudformation package` tải nested template lên bucket artifact.
5. CodePipeline deploy artifact đã đóng gói bằng CloudFormation.

Tạo pipeline bằng PowerShell (một stack, tự tạo repo + artifact bucket):

```powershell
aws cloudformation deploy `
  --template-file pipeline/template.yaml `
  --stack-name secure-vpc-lab-cfn-pipeline `
  --region ap-southeast-2 `
  --capabilities CAPABILITY_NAMED_IAM `
  --parameter-overrides DeployAllowedSshCidr=YOUR_PUBLIC_IP/32
```

Lấy thông tin repo và bucket sau khi stack hoàn tất:

```powershell
aws cloudformation describe-stacks `
  --stack-name secure-vpc-lab-cfn-pipeline `
  --region ap-southeast-2 `
  --query "Stacks[0].Outputs"
```

Push mã nguồn hiện tại vào branch `main` của CodeCommit (pipeline cần commit
đầu tiên mới chạy):

```powershell
$repoUrl = "<RepositoryCloneUrl>"
git remote add codecommit $repoUrl
git push codecommit main
```

## Kiểm tra và lưu ý vận hành

Chạy `cfn-lint` trên template gốc và tất cả module:

```powershell
cfn-lint cloudformation/template.yaml `
  cloudformation/modules/vpc/template.yaml `
  cloudformation/modules/nat_gateway/template.yaml `
  cloudformation/modules/route_tables/template.yaml `
  cloudformation/modules/security_groups/template.yaml `
  cloudformation/modules/ec2/template.yaml
```

Chạy `cfn-guard` trên các module có kiểm soát bảo mật được định nghĩa:

```powershell
cfn-guard validate --data cloudformation/modules/security_groups/template.yaml --rules cloudformation/rules.guard
cfn-guard validate --data cloudformation/modules/ec2/template.yaml --rules cloudformation/rules.guard
```

CloudFormation thực hiện kiểm tra phía dịch vụ khi tạo/cập nhật stack; các
kiểm tra này không thay thế lint hoặc kiểm tra tuân thủ tại máy local.
Parameter AMI mới nhất có thể trỏ tới AMI mới hơn trong lần thao tác stack sau.
Cập nhật `ImageId` của EC2 có thể thay thế instance; hãy xem change set trước
khi cập nhật môi trường production. Các instance và NAT Gateway trong bài lab
không phải thiết kế production đa AZ.

NAT Gateway và tài nguyên IPv4 public/EIP có thể phát sinh chi phí trong thời
gian được cấp phát. Hãy xóa stack gốc sau khi hoàn thành bài lab và xác nhận
việc xóa đã hoàn tất. Không đưa secret vào parameter, metadata của template
hoặc source control.
