# Terraform Exam — S3 Remote Backend + Peered VPC Stack

Two-stage Terraform setup in `ap-southeast-1`:

1. **`backend/`** — bootstrap. Creates the S3 state bucket + DynamoDB lock table using **local state**.
2. **`main/`** — the real stack (2 peered VPCs, subnets, SGs, EC2s) with its state stored in **S3**.

The backend stack cannot be initialised until the bootstrap stack exists, so run `main/` first.

## Layout

```
tf-exam/
├── backend/                       # bootstrap: state bucket + lock table (local state)
│   ├── main.tf                 # aws_s3_bucket, aws_s3_bucket_versioning, aws_dynamodb_table
│   ├── variables.tf
│   └── output.tf               # backend_s3_config, bucket/table names + ARNs
└── main/                    # workload: remote S3 backend
    ├── backend.tf              # terraform { backend "s3" {} }  (partial config)
    ├── backend.hcl             # bucket / region / dynamodb_table / key / encrypt
    ├── main.tf                 # VPCs, subnets, IGW, route tables, SGs, key pair, EC2s
    ├── peering.tf              # peering connection + routes in both VPCs
    ├── providers.tf
    ├── variables.tf
    ├── output.tf
    └── terraform.tfvars        # allowed_cidr_block (your public IP)
```

## What gets created

| Component | App side | DB side |
| --------- | -------- | ------- |
| VPC | `App-VPC` `10.0.0.0/16` | `DB-VPC` `10.1.0.0/16` |
| Subnet | public `10.0.1.0/24` (AZ `ap-southeast-1a`) | private `10.1.1.0/24` (AZ `ap-southeast-1a`) |
| Route table | default route → IGW | no default route |
| Security group | allows all from `10.1.0.0/16` + SSH from `allowed_cidr_block` | allows all from `10.0.0.0/16` + SSH from `allowed_cidr_block` |
| EC2 | `Instance_App_VPC`, `t2.micro`, public IP | `Instance_DB_VPC`, `t2.micro`, private IP only |
| Peering | `AppVPC-DBVPC-Peering` (`pcx-...`), auto-accepted, routes added in both route tables |

Shared key pair `proidhi-devops` is created from `~/.ssh/por-lab-key.pub` and attached to both instances.

## Prerequisites

- Terraform >= 1.5.0 (developed against 1.17.1), AWS provider >= 6.28.0
- AWS credentials for the target account, `region = ap-southeast-1`
- An SSH public key at `~/.ssh/por-lab-key.pub`

  ```bash
  ssh-keygen -t rsa -b 4096 -f ~/.ssh/por-lab-key -C "proidhi-devops"
  ```

- `allowed_cidr_block` in `backend/terraform.tfvars` set to your own public IP, otherwise SSH is blocked:

  ```bash
  echo "allowed_cidr_block = \"$(curl -s https://checkip.amazonaws.com)/32\"" > backend/terraform.tfvars
  ```

## How to run

### Step 1 — bootstrap the state backend

```bash
cd main
terraform init
terraform apply
```

Expected output (values match your account):

```
state_bucket_name          = "z-tf-state-bucket-poridhi-lab"
state_bucket_arn           = "arn:aws:s3:::z-tf-state-bucket-poridhi-lab"
state_bucket_region        = "ap-southeast-1"
state_bucket_versioning_status = "Enabled"
lock_table_name            = "terraform_state_lock"
lock_table_arn             = "arn:aws:dynamodb:ap-southeast-1:<account>:table/terraform_state_lock"
lock_table_hash_key        = "LockID"
backend_s3_config = {
  "bucket"         = "z-tf-state-bucket-poridhi-lab"
  "dynamodb_table" = "terraform_state_lock"
  "encrypt"        = true
  "region"         = "ap-southeast-1"
}
```

Apply ends with `Apply complete! Resources: 3 added, 0 changed, 0 destroyed.`

### Step 2 — run the workload with the remote backend

`backend/backend.hcl` already carries the bucket, region, lock table, state key `dev/ec2.tfstate` and `encrypt = true`, so it is passed at init time:

```bash
cd ../backend
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

Expected result: `terraform init` reports `Successfully configured the backend "s3"!`, and `apply` ends with `Apply complete! Resources: 17 added, 0 changed, 0 destroyed.`

### Step 3 — check the deployed stack

```bash
terraform output
terraform state list
```

```
app_vpc_id              = "vpc-041260d5ee73c6480"
app_vpc_cidr            = "10.0.0.0/16"
app_public_subnet_id    = "subnet-0485d10835fdc4dde"
app_igw_id              = "igw-074162ac44d61fd27"
app_route_table_id      = "rtb-02e239cc9f734cf9b"
app_security_group_id   = "sg-09cd036581f464028"
app_instance_id         = "i-0ce44970f7b91754b"
app_instance_private_ip = "10.0.1.145"
app_instance_public_ip  = "18.141.239.191"
db_vpc_id               = "vpc-0ffaf33ac014ccf11"
db_vpc_cidr             = "10.1.0.0/16"
db_private_subnet_id    = "subnet-04b38a62627de110a"
db_route_table_id       = "rtb-0f99e5f4fdf169298"
db_security_group_id    = "sg-09baf2a1d4c0f9ec0"
db_instance_id          = "i-082a8c6d7cd2be530"
db_instance_private_ip  = "10.1.1.21"
db_instance_public_ip   = ""            # private subnet, no public IP
peering_connection_id   = "pcx-04a32990b0f7eeed3"
peering_status          = "active"
key_pair_name           = "proidhi-devops"
```

State for this stack lives in `s3://z-tf-state-bucket-poridhi-lab/dev/ec2.tfstate`.

### Step 4 — connect

SSH to the public instance with the generated key:

```bash
ssh -i ~/.ssh/por-lab-key ec2-user@<app_instance_public_ip>
```

The DB instance is private-only — reach it from the App instance across the peering connection, e.g. `ssh -i ~/.ssh/por-lab-key ec2-user@10.1.1.21`.

## Notes

- **Order matters.** `backend/` init fails if the bucket and lock table do not exist yet, because `main/` creates them.
- **Deprecation warning.** Terraform prints `The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile" instead.` — harmless for now, but `backend.hcl` can be migrated to `use_lockfile = true` later.
- **`.tfvars` is git-ignored.** `backend/terraform.tfvars` holds your public IP and will not be committed.
- **Teardown.** Destroy the workload first (`cd backend && terraform destroy`) — the S3 bucket has `force_destroy = false`, so it cannot be deleted while it still holds state objects.
