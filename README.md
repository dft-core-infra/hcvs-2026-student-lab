# HCVS 2026 Cloud Lab — Student Guide

Welcome! In this lab you will deploy your **first Virtual Machine and a storage
container in Azure using Terraform**.

## The scenario

A UNICEF country office stores vaccines in fridges that must stay between
**2 °C and 8 °C**. Each fridge logs its temperature in a CSV file
(`data/fridges.csv`). Your job: deploy the infrastructure, then run a script
that reads the file and flags fridges out of range.

## What you will build

```mermaid
flowchart LR
  SA["Shared storage saucefdevzus2lab<br/>your container: fridge-data-XX"] -->|CSV| VM["Linux VM<br/>check-fridges.sh"]
  BAS["Azure Bastion<br/>(organisers)"] -->|SSH| VM
```

- A **container** in the shared storage account where the temperature file is uploaded
- A **Linux VM** in your own network subnet, reached through Azure Bastion

## Before you start

- [ ] You received your Azure sign-in details (email + temporary password)
- [ ] You know your participant number (e.g. `p01`) — it appears in your resource names
- [ ] You have an SSH key pair — generate one with `ssh-keygen -t ed25519` if needed (Terraform asks for the public key)
- [ ] Git and Terraform are installed on your machine

## Steps

### 1. Clone this repo and create a branch

```bash
git clone https://github.com/dft-core-infra/hcvs-2026-student-lab
cd hcvs-2026-student-lab
git checkout -b lab/<your-participant-id>
```

TODO: expand with screenshots for beginners.

### 2. Deploy with Terraform

First tell Terraform who you are — create a file `terraform/lab.tfvars`:

```hcl
participant_id        = "p01"   # ← your participant number
admin_ssh_public_key  = file("~/.ssh/id_ed25519.pub")
```

Then deploy:

```bash
cd terraform
terraform init
terraform plan  -var-file=lab.tfvars
terraform apply -var-file=lab.tfvars
```

Terraform creates your container, your network interface and your VM in the
shared lab resource group the organisers prepared. When it finishes, note the
outputs — you need the **container name** and **storage account name** in
step 4.

> What each command does: `init` downloads the Azure provider plugin ·
> `plan` shows what will be created (nothing yet) · `apply` creates it.

### 3. Upload your temperature file

From your own machine (you are signed in with your lab account):

```bash
az login
az storage blob upload \
  --account-name saucefdevzus2lab \
  --container-name fridge-data-p01 \   # ← your container, from the outputs
  --name fridges.csv \
  --file ../data/fridges.csv \
  --auth-mode login \
  --overwrite
```

### 4. Connect to the VM and run the fridge check

In the Azure Portal: **Resource groups → RG-UCEFDEV-ZUS2-HCVS-LAB → your VM →
Connect → Bastion → connect with your SSH key**. Then on the VM:

```bash
fetch-fridges.sh saucefdevzus2lab fridge-data-p01   # downloads your CSV
check-fridges.sh                                    # flags fridges outside 2–8 °C
```

The sample data has 2 fridges out of range — the script prints `ALERT` lines
for them and finishes with `Done: 2 fridge(s) out of range.`

### 5. Clean up (important!)

```bash
terraform destroy -var-file=lab.tfvars
```

Always destroy when you finish — the lab resource group is shared, and leaving
VMs running costs money and clutters everyone's view.

## Troubleshooting

Something not working? Ask your facilitator — they have the troubleshooting
page open.