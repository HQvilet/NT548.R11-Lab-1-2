# Quy trình tự động triển khai Terraform

Tài liệu này mô tả đúng hành vi của workflow
[`terraform.yml`](../.github/workflows/terraform.yml), cách chuẩn bị GitHub
Actions, chạy triển khai/hủy tài nguyên và các giới hạn hiện tại.

## 1. Tổng quan luồng chạy

```text
push / pull request vào main
          |
          +--> Checkov quét terraform/
          |
          +--> Terraform fmt -> init -> validate -> test -> plan
                                      |
                           có AWS credentials?
                              /           \
                            không          có
                             |              |
                    chỉ validate/test   dùng S3 state
                                            |
                                  PR: chỉ plan, không apply
                                  push main: apply plan

workflow_dispatch(action=destroy)
          |
          +--> Terraform init S3 -> terraform destroy
```

Workflow chạy trên `ubuntu-latest` và dùng Terraform `~1.10.0`. Cấu hình trong
`versions.tf` yêu cầu Terraform từ `1.10.0` trở lên.

## 2. Khi nào workflow chạy?

| Sự kiện | Checkov | Terraform kiểm tra/plan | Thay đổi tài nguyên AWS |
|---|---|---|---|
| Pull request vào `main` | Chạy | Chạy format, init, validate, test; có plan nếu có credentials | Không apply |
| Push/merge vào `main` | Chạy | Chạy format, init, validate, test và plan nếu có credentials | Apply plan nếu có credentials |
| Chạy thủ công, chọn `apply` | Chạy | Chạy format, init, validate, test và plan nếu có credentials | Apply nếu có credentials và chọn branch `main` |
| Chạy thủ công, chọn `destroy` | Bỏ qua | Job apply bỏ qua; job destroy chạy nếu có credentials | Hủy tài nguyên được quản lý trong state |

`workflow_dispatch` mặc định chọn `apply`. Để hủy, vào **Actions → Terraform
CI/CD & Checkov Security Scan → Run workflow**, chọn branch `main`, chọn
`destroy`, rồi xác nhận chạy. `destroy` xóa tài nguyên AWS trong state của
module này; kiểm tra đúng branch, state và AWS account trước khi chạy.

PR từ fork thường không được GitHub cấp repository secrets. Vì thế các PR đó
chỉ chạy kiểm tra không cần AWS; chúng không tạo plan với AWS credentials.

## 3. Các bước trong job Terraform

Job Terraform đặt working directory là `terraform/` và thực hiện:

1. Checkout repository, cài Terraform `~1.10.0`, rồi chạy
   `terraform fmt -check -recursive`.
2. Nếu có cả hai AWS secrets, cấu hình AWS credentials cho region
   `ap-southeast-2` rồi chạy `terraform init` với S3 backend.
3. Nếu không có credentials, chạy `terraform init -backend=false`. Khi đó
   workflow chỉ kiểm tra mã; không đọc/ghi state S3 và không chạy plan/apply.
4. Chạy `terraform validate` và `terraform test`.
5. Nếu có credentials, tạo plan bằng
   `terraform plan -input=false -no-color -out=tfplan`.
6. Chỉ trên push vào `main` hoặc workflow dispatch từ `main`, áp dụng đúng plan
   đã tạo bằng `terraform apply -auto-approve -input=false tfplan`.

Apply dùng file `tfplan` được tạo trong cùng job thay vì tạo plan mới. Workflow
không tải file này làm artifact hay đăng plan lên PR, nên reviewer không xem
được plan trong giao diện GitHub từ cấu hình hiện tại. Workflow **tự động apply
sau khi push vào `main`**, không yêu cầu phê duyệt thủ công trong GitHub Actions.
Nên bật branch protection và yêu cầu review trước khi merge.

## 4. Checkov

Job `checkov` quét Terraform trong `terraform/` bằng
`bridgecrewio/checkov-action@v12`. Hiện `soft_fail: true`, nên phát hiện vi
phạm sẽ được báo cáo nhưng không làm job thất bại. Nếu muốn bắt buộc sửa lỗi
trước khi merge, cần cân nhắc đổi sang chế độ fail cứng sau khi xử lý các finding
hiện có.

## 5. Cấu hình GitHub Actions

Trong **Repository → Settings → Secrets and variables → Actions**, workflow
hiện dùng:

- `AWS_ACCESS_KEY_ID` — access key của IAM principal.
- `AWS_SECRET_ACCESS_KEY` — secret tương ứng.
- `TF_VAR_allowed_ssh_cidr` — tùy chọn; CIDR được phép SSH vào public EC2.

Nếu không đặt `TF_VAR_allowed_ssh_cidr`, workflow dùng `203.0.113.10/32`.
Đây là CIDR tài liệu/test, không phải IP truy cập thực tế; hãy đặt secret thành
địa chỉ public của bạn theo dạng `x.x.x.x/32` để có thể SSH. Không đặt private
key EC2 hoặc thông tin đăng nhập trong repository.

Workflow kiểm tra sự tồn tại của hai AWS secrets để quyết định có chạy các bước
dùng AWS hay không; điều này không xác nhận key còn hiệu lực hoặc có đủ quyền.
Key sai hoặc IAM policy thiếu quyền sẽ làm bước cấu hình credentials, init,
plan, apply hoặc destroy thất bại.

Hiện workflow dùng key dài hạn, không dùng OIDC. Với cấu hình production, nên
chuyển sang GitHub Actions OIDC: cấp `id-token: write`, tạo IAM role với trust
policy giới hạn đúng `repo:HQvilet/NT548.R11-Lab-1-2` và branch/environment,
rồi để workflow nhận temporary credentials. Không cấp quyền AWS cho job
Checkov nếu job đó chỉ quét mã như cấu hình hiện tại.

## 6. S3 backend và state

Backend đang khai báo trực tiếp trong `versions.tf`:

- Bucket: `terraform-backend-s3-107651266549-ap-southeast-2-an`
- Region: `ap-southeast-2`
- State key: `terraform/terraform.tfstate`
- Bật mã hóa và khóa state bằng S3 lock file (`use_lockfile = true`).

Backend **không tự tạo bucket**. Bucket phải tồn tại trước khi chạy
`terraform init`; nên giữ private, bật versioning, bật mã hóa và giới hạn IAM vào đúng
bucket/state/lock objects. Terraform state có thể chứa dữ liệu nhạy cảm; không
commit state, plan hoặc credentials lên GitHub. Các lần chạy CI có credentials
dùng chung state này, tránh tình trạng runner riêng lẻ không có state để destroy.

Nếu đang chuyển state local hiện có sang backend S3, sao lưu state trước rồi
chạy `terraform init -migrate-state` khi được Terraform hỏi/chấp thuận việc di
chuyển. Không xóa bucket/state để xử lý lỗi lock; trước tiên xác minh có phiên
Terraform nào đang chạy hay không.

## 7. Chạy tại máy local

Trong PowerShell:

```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Đặt allowed_ssh_cidr thành IP public của bạn dạng x.x.x.x/32
terraform init
terraform fmt -recursive
terraform validate
terraform test
terraform plan
terraform apply
```

AWS CLI/profile phải có credentials và quyền cần thiết cho cả backend lẫn tài
nguyên AWS. `allowed_ssh_cidr` là biến bắt buộc nếu chưa truyền trong
`terraform.tfvars`/environment. Để xem output sau apply:

```powershell
terraform output vpc_id
terraform output public_instance_public_ip
terraform output private_instance_id
```

Khi kết thúc lab, hủy tài nguyên bằng `terraform destroy`. Không dùng state local
khác để destroy tài nguyên đã tạo từ S3 backend.

## 8. Tài nguyên và chi phí

Terraform tạo VPC, subnet public/private, Internet Gateway, NAT Gateway, route
tables, security groups và hai EC2. NAT Gateway và Elastic IP có thể phát sinh
chi phí khi còn tồn tại; kiểm tra AWS billing và destroy lab sau khi dùng xong.

## 9. Khắc phục lỗi thường gặp

- **Chỉ thấy Checkov/validate/test, không có plan:** hai AWS secrets chưa được
  cấu hình; đây là chế độ validation-only có chủ đích.
- **`AccessDenied` khi `terraform init`:** kiểm tra credentials và IAM quyền
  truy cập state/lock objects trong bucket backend.
- **Không tìm thấy bucket hoặc sai region:** xác nhận bucket tồn tại và `region`
  trong `versions.tf` đúng region của bucket.
- **Không tạo được EC2/network:** IAM principal có thể thiếu quyền Terraform
  cần để đọc/ghi các tài nguyên EC2/VPC; xem lỗi cụ thể trong log `plan`/`apply`.
- **Checkov báo finding nhưng workflow vẫn xanh:** hiện `soft_fail: true`.
- **Không truy cập được SSH:** kiểm tra `TF_VAR_allowed_ssh_cidr`, key pair và
  public IP output; fallback CIDR không phải địa chỉ IP thực của bạn.
