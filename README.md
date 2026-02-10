# Azure Lift-and-Shift Migration Project (Terraform)

## Overview

This project demonstrates a **real-world lift-and-shift migration** using **Microsoft Azure** and **Terraform**, simulating the migration of an on-premises two-tier application (Web + Database) into a target Azure environment **without refactoring the application**.

The focus is on:
- Infrastructure-as-Code (IaC)
- Secure networking
- Controlled cutover
- Operational readiness (monitoring + alerts)
- Cost-conscious design

---

## Architecture Summary

**Source Environment**
- VNet: `10.10.0.0/16`
- Web VM (Nginx)
- Database VM (PostgreSQL)

**Target Environment**
- VNet: `10.20.0.0/16`
- Web VM (Nginx)
- Database VM (PostgreSQL)

**Shared Components**
- Jumpbox (management access only)
- VNet Peering (source ↔ target)
- Network Security Groups (least privilege)
- Azure Monitor + Log Analytics

---

## Tools & Technologies

- **Terraform**
- **Azure Virtual Machines (Linux)**
- **Azure Virtual Networks & NSGs**
- **Azure Monitor & Log Analytics**
- **PostgreSQL**
- **Nginx**
- **Azure CLI**
- **SSH / ProxyJump**

---

## Project Phases

Each phase includes validation steps and written evidence stored in the `/evidence` directory.

---

### Phase 1 – Foundation & Networking
**Objective:** Build isolated source and target networks.

**Key Activities:**
- Resource group creation
- VNets and subnets
- NSGs with restricted access

📄 Evidence: `evidence/phase1-foundation.txt`

---

### Phase 2 – Compute Deployment
**Objective:** Deploy compute resources using Terraform.

**Key Activities:**
- Jumpbox, web, and database VMs
- SSH key injection
- Cost-effective VM sizing

📄 Evidence: `evidence/phase2-compute.txt`

---

### Phase 3 – Connectivity
**Objective:** Enable secure communication between environments.

**Key Activities:**
- Bidirectional VNet peering
- Controlled routing between tiers

📄 Evidence: `evidence/phase3-connectivity.txt`

---

### Phase 4 – Environment Validation
**Objective:** Validate baseline functionality before migration.

**Key Activities:**
- Nginx verification
- PostgreSQL service validation
- Tier-to-tier connectivity testing

📄 Evidence: `evidence/phase4-validation.txt`

---

### Phase 5 – Database Migration (Lift & Shift)
**Objective:** Migrate database without modifying schema or application.

**Key Activities:**
- Database creation and seeding
- `pg_dump` from source
- Secure transfer via jumpbox
- `pg_restore` on target
- Data integrity validation

📄 Evidence: `evidence/phase5-migration.txt`

---

### Phase 6 – Cutover
**Objective:** Transition production workload to target environment.

**Key Activities:**
- Target environment declared production
- Source retained as rollback option
- Validation completed with no rollback required

📄 Evidence: `evidence/phase6-cutover.txt`

---

### Phase 7 – Monitoring & Alerts
**Objective:** Ensure operational readiness post-migration.

**Key Activities:**
- Log Analytics Workspace deployment
- Azure Monitor Agent on all VMs
- Data Collection Rules (syslog + performance)
- CPU utilization alert

📄 Evidence: `evidence/phase7-monitoring.txt`

---

### Phase 8 – Cost Control & Cleanup
**Objective:** Minimize ongoing cloud spend.

**Key Activities:**
- VM deallocation
- Infrastructure teardown available via Terraform
- Code and evidence preserved in GitHub

📄 Evidence: `evidence/phase8-cost-control.txt`

---

## Validation Highlights

- Source Web → Source DB: **PASS**
- Target Web → Target DB: **PASS**
- Data integrity preserved (row count matched)
- Monitoring enabled and verified
- Cutover completed without rollback

---

## Cost Considerations

- Used free-tier and low-cost VM sizes
- No paid DNS or load balancer
- VMs deallocated after completion
- Designed to be completed at **near-zero cost**

---

## How to Reproduce

```bash
terraform init
terraform plan
terraform apply
