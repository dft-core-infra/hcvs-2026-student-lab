<p align="center">
  <img src="assets/teamone/logo.png" alt="Technology Core Infrastructure logo" width="190">
</p>

# HCVS 2026 Cloud Lab — Student Guide

<p align="center">
  <img src="assets/teamone/CORY Hello!.png" alt="Cory welcomes you to the HCVS 2026 Cloud Lab" width="180">
</p>

Welcome! In this lab you will deploy your **first Virtual Machine and a storage
container in Azure using Terraform**.

> 📖 **Need the theory or architecture diagram?** Read the
> **[Lab Website](https://hcvs2026.ucefdev.org)** first —
> this repo stays focused on the hands-on steps.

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

<img src="assets/teamone/CORY Laptop 3.png" alt="Cory working on a laptop" width="190" align="right">

- [ ] You received your Azure sign-in details (email + temporary password)
- [ ] You know your participant number (e.g. `p01`) — it appears in your resource names
- [ ] You have an SSH key pair — generate one with `ssh-keygen -t ed25519` if needed (Terraform asks for the **public** key)
- [ ] **Git**, **Terraform**, and **Azure CLI (`az`)** are installed on your machine

## Steps

### 1. Clone this repo and create a branch

```bash
git clone https://github.com/dft-core-infra/hcvs-2026-student-lab
cd hcvs-2026-student-lab
git checkout -b lab/<your-participant-id>
```

### 2. Deploy with Terraform

First sign in to Azure:

```bash
az login
```

Then tell Terraform who you are — copy `terraform/lab.tfvars.example` to
`terraform/lab.tfvars` and fill in your values. Print your public key with
`cat ~/.ssh/id_ed25519.pub` and paste the whole line into `admin_ssh_public_key`
(`.tfvars` files do not support `file()`):

```hcl
subscription_id      = "eb201104-508f-440f-8c8c-2b1932127434"
participant_id       = "p01"   # ← your participant number
admin_ssh_public_key = "ssh-ed25519 AAAA...paste-your-public-key-here"
```

Now deploy:

```bash
cd terraform
terraform init
terraform plan  -var-file=lab.tfvars
terraform apply -var-file=lab.tfvars
```

Terraform creates your container, your network interface and your VM in the
shared lab resource group the organisers prepared. When it finishes, note the
outputs (or re-print them anytime with `terraform output`) — you need the
**container name** and **storage account name** in steps 3 and 4.

> What each command does: `init` downloads the Azure provider plugin ·
> `plan` shows what will be created (nothing yet) · `apply` creates it.

### 3. Upload your temperature file

From your own machine (replace `fridge-data-p01` with your container name):

```bash
az storage blob upload \
  --account-name saucefdevzus2lab \
  --container-name fridge-data-p01 \
  --name fridges.csv \
  --file ../data/fridges.csv \
  --auth-mode login \
  --overwrite
```

### 4. Connect to the VM and run the fridge check

1. Open the [Azure Portal](https://portal.azure.com), go to **Resource groups →
   `RG-UCEFDEV-ZUS2-HCVS-LAB`**, and click your VM (`vm-ucefdev-zus2-pXX`):

   ![Azure Portal: finding your VM in RG-UCEFDEV-ZUS2-HCVS-LAB](images/portal-resource-group.svg)

2. In the left menu click **Connect → Bastion**, choose
   **SSH Private Key from Local File**, enter username `azureuser`, select your
   **private** key (`~/.ssh/id_ed25519`, not `.pub`), and click **Connect**:

   ![Azure Portal: connecting to your VM with Azure Bastion](images/portal-bastion-ssh.svg)

3. In the browser terminal that opens, download your CSV and run the checker
   (replace `fridge-data-p01` with your container name):

   ```bash
   fetch-fridges.sh saucefdevzus2lab fridge-data-p01   # downloads your CSV
   check-fridges.sh                                    # flags fridges outside 2–8 °C
   ```

   The sample data has 2 fridges out of range — you should see `ALERT` lines
   for `F-02` (9.3 °C) and `F-04` (1.4 °C), ending with
   `Done: 2 fridge(s) out of range.`:

   ![Terminal output from fetch-fridges.sh and check-fridges.sh](images/vm-script-output.svg)

### 5. Clean up (important!)

```bash
terraform destroy -var-file=lab.tfvars
```

Always destroy when you finish — the lab resource group is shared, and leaving
VMs running costs money and clutters everyone's view.

## Troubleshooting

Something not working? Check the
**[Troubleshooting page](https://lemon-wave-0a916600f.8.azurestaticapps.net/troubleshooting/)**
or ask your facilitator.
