# CodePipeline resources

Folder này tạo toàn bộ tài nguyên pipeline bằng một CloudFormation stack:

- S3 bucket private cho pipeline và template artifact
- CodeCommit repository
- IAM role cho CodeBuild
- IAM role cho CloudFormation deploy
- IAM role cho CodePipeline
- CodeBuild project
- CodePipeline với Source, Build/Validate và Deploy stages

Deploy stack:

```powershell
aws cloudformation deploy `
  --template-file pipeline/template.yaml `
  --stack-name secure-vpc-lab-cfn-pipeline `
  --region ap-southeast-2 `
  --capabilities CAPABILITY_NAMED_IAM `
  --parameter-overrides DeployAllowedSshCidr=YOUR_PUBLIC_IP/32
```

Sau khi stack hoàn tất, lấy tên repository và clone URL:

```powershell
aws cloudformation describe-stacks `
  --stack-name secure-vpc-lab-cfn-pipeline `
  --region ap-southeast-2 `
  --query "Stacks[0].Outputs"
```

Push repository hiện tại sang branch `main` của CodeCommit:

```powershell
$repoUrl = "<RepositoryCloneUrl>"
git remote add codecommit $repoUrl
git push codecommit main
```

Pipeline cần commit đầu tiên mới chạy. File `buildspec.yml` và `.taskcat.yml`
phải nằm ở thư mục gốc repository; pipeline sẽ dùng chúng trong Source artifact.
