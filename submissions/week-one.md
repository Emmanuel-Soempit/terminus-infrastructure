# Week One: Terminus Infra

## What I built
I spent week one building the terminus base envrionment. I carved out the folder structrue as required by the  task.
- Bootstrap: This folder holds the terminus module that manages the general state of the main terminus module, I see this module as parallel to the main one, as the state of a system must persist outside of the system. Within it i had to create a standalone resource group an storage container. THe azure client config is a configuration that unblocks a 403 error I wasn getting on terraform apply, it grants a read and write permission.

- Modules: This folder holds the base modules that terminus relies on. Modules house building blocks we term as resources, beow are the list of moudles created:
  - resource-group: this module creates a resource group, it is used to group resources together.
  - key-vault: primarily meant to store sensitive values likes secrets.
  - log-analytics: this module collectes logs from all azure resources, with the preconfigured retention_in_days set to 30 days.
  - network: so far I find this module to be the most interesting. Through it I get to see that every resource by itself is standalone, we first create a virtual network with the recommeded address space, then we create the subnets independently. After that we create the nat gateway and the public ip address, we then create another resouce to associate the nat gateway and the IP and the pair essentially creates a connection ready to be used by other resource, these resource in question are the subnest, we create distinct association resources for each subnet resource that needs them which is determine by the nat_gateway flag in the subnet configuration. 
  - storage: this module creates a storage account, it is used to store data with technologies like postgres, redis, etc. Usally this needs a private ip to expose it into our vnet.
  - container-registy: this module creates a private container registry, it is used to store docker images.

- Terminus: This folder contains the root level configuration of the terminus envrionment, here we import all modules and configure the right env values to plug into them during runtime. The providers block is where we define the azure provider and its configuration. The version block is where we define the version of the azure provider, and lock them to prevent unexpected updates.


## What I chose not to do, and why
   I did all that week one's task required.

## Evidence

A. Initial Create Image
   ![alt text](evidence/week-01/image-1.png)  ![alt text](evidence/week-01/image-2.png) ![alt text](evidence/week-01/image-3.png)
   ![alt text](evidence/week-01/image-4.png) ![alt text](evidence/week-01/image-5.png)

B. Smoke Test Image before destroy
  ![alt text](evidence/week-01/image-6.png)

C. Destroy Image
  ![alt text](evidence/week-01/image-7.png) ![alt text](evidence/week-01/image-8.png)

D. Verify group deletion
  ![alt text](evidence/week-01/image-9.png)

E. Re-Create Image
![alt text](evidence/week-01/image-10.png) ![alt text](evidence/week-01/image-11.png)
  
F. Smoke Test Image after re-create
  ![alt text](evidence/week-01/image-12.png)

G. Terraform Plan
  ![alt text](evidence/week-01/image-13.png)


H. State lock  Error and State container listing
  ![alt text](evidence/week-01/image-14.png)  ![alt text](evidence/week-01/image-15.png)
   
I. Workspace Guard Failure
  ![alt text](evidence/week-01/image-16.png)

J. Pre-commit run
  ![alt text](evidence/week-01/image-17.png)
  

## AI use (tools, where you used them, what you changed)
  Primarily I use devin, so I went ahead with using it, particluar the swe agent. This model helped me understand the distince module, I also used chat GPT and Google search to compare the agents answers to my questions and get a better understanding of terraform and it's concepts. SWE - in ask mode, generated some code for me which I checked against the azurerm documentations. Some attributes generated were deprecated eg the   enable_rbac_authorization that now uses   rbac_authorization_enabled on the key vault. The naming coventions, folder and files creations, and the overall structure were all done by me, For codes that were generated, I manually wrote, this was solely to gain familiraity with the environment, and at the end of this task I can say I have a better understanding of terraform, it's concepts and syntax.

## Known gaps
  For now no know gaps, excepts speculations around things like now subnet prefix will be tied to the actual applications running in the vnet.
  and some other things I should find out as the cohort progresses.

## Cost log

| Date | Start | End | What was running | Estimate | Actual cost | Gap | Why |
|---|---|---|---|---|---|---|---|
| 2026-12-01 |  |  | `rg_terminus_dev_sfn` — VNet, NAT gateway + public IP, ACR, Key Vault, Log Analytics workspace, Storage account; `rg-terminus-tfstate` — Terraform state storage |  | 1.0621 USD (dev 1.0619 + state 0.0002) |  |  |

## Week One Questions

### 1. One dependency Terraform inferred, and one I had to make explicit

The inferred one is the storage module getting `log_analytics_workspace_id = module.log_analytics.workspace_id`. I believe this because the value comes from another module, so terraform has to work out on its own that the workspace has to exist before the storage diagnostic can be created.

The explicit one is the NAT gateway. In `dev.tfvars` a subnet only says `nat_gateway = true`, which is just a true/false value and not a reference to any resource, so Terraform has no way to know the subnet association depends on the NAT gateway and public IP. I had to create `azurerm_subnet_nat_gateway_association` and hand it both `subnet_id` and `nat_gateway_id`. Without it nothing would attach the gateway, the subnets would have no outbound path through the static public IP, and Terraform could try to build the association before the gateway exists.

### 2. What the second terminal's lock error protected me from

The second terminal tried to run Terraform while the first one still had the state lock, so it stopped instead of running. That lock is what stops two processes from writing the same state file at the same time, this was also metioned in the last class. If it was not there, the second run could plan against old state and then overwrite the first run's write, I think of it as synonymous to git's version control that tries to avoid merge conflicts.

### 3. What I changed so the rebuild came back with the same names and no changes

The names themselves come from `locals.tf`, built from the values in `dev.tfvars`, so a rebuild calculates the same strings instead of me typing them again. The state also lives in its own storage account (`rg-terminus-tfstate`) outside the main resource group, so destroying the environment does not destroy the record of it, and the rebuild writes back to the same key.

### 4. Workspaces plus tfvars vs a directory per environment

The guard is the precondition in `modules/resource-group/main.tf` that fails when `var.environment` does not match `terraform.workspace`. It protects against the wrong pair, for example applying `dev.tfvars` while the `default` or `prod` workspace is selected. Without it, that apply would write dev resources into the prod state file, and since state is the only record of what exists, the next prod run could try to remove or recreate things that were never part of prod.

Somethign worth noting is checkov. It seemed robust returning alot of errors, and here I needed the help of AI to understand it fully, certain checkov comments serve as flags to for checkov to skip certain checks, just thought that was interesting.