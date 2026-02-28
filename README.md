<div align="center">

# infra-tastic

Welcome to our SDI (WS25) repository

<div style="display:flex; justify-content: center;">
<a href="https://developer.hashicorp.com/terraform">
<img src="docu/img/terraform_logo.png" alt="Terraform logo" title="Terraform logo" height="100" style="border-radius: 1rem; margin: 0.5rem;"/> 
</a>

<a href="https://www.hetzner.com/cloud/">
<img src="docu/img/hetzner_logo.webp" alt="Hetzner logo" title="Hetzner logo" height="100" style="border-radius: 1rem; margin: 0.5rem;"/> 
</a>
</div>

Group 8 members:

[![Member-se109](https://img.shields.io/badge/Sonja_Ebel-se109-blue)](https://gitlab.mi.hdm-stuttgart.de/users/se109/)
[![Member-jb321](https://img.shields.io/badge/Julian_Beck-jb321-blue)](https://gitlab.mi.hdm-stuttgart.de/users/jb321/)

</div>

## Table of Contents

1. [Introduction](#introduction)
2. [Requirements - Installation](#requirements---installation)
3. [Usage](#usage)
4. [Project layout](#project-layout)

## Introduction
Throughout this course, we completed a series of 29 exercises to demonstrate practical skills in cloud infrastructure management. The exercises were solved using the [course slides](https://medieninformatik.cloud/sdi.html) and also external resources, including the [official Terraform documentation](https://developer.hashicorp.com/terraform/docs), community forums, and technical blog articles.

**The solutions to the exercises are [here](https://gitlab.mi.hdm-stuttgart.de/jb321/infra-tastic/-/tree/main/exercises)** (it is recommended to clone the repository)

Additionally, a part of the course assignment was to document the procedure starting from exercise number 13.

**The documentation is publicly hosted [here](https://infra.julianeliasbeck.de)**

## Requirements - Installation
 - [ ] [Terraform installation](#terraform-installation)
 - [ ] [SSH installation](#)
 - [ ] [Register to Hetzner and create API key](#register-to-hetzner-and-create-api-key)
 - [ ] [Export secrets to environment variables](#export-secrets-to-environment-variables)

### Terraform installation [[Official installation Guide](https://developer.hashicorp.com/terraform/install)]
 - Linux:
    - Ubuntu:
        ```bash
        wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
        sudo apt update && sudo apt install terraform
        ```
    - Fedora:
        ```bash
        wget -O- https://rpm.releases.hashicorp.com/fedora/hashicorp.repo | sudo tee /etc/yum.repos.d/hashicorp.repo
        sudo yum list available | grep hashicorp
        sudo dnf -y install terraform
        ```
    - [Download and install binary](https://developer.hashicorp.com/terraform/install#linux)
- Windows:
    - [Download and install binary](https://developer.hashicorp.com/terraform/install#windows)

### SSH installation
 - Linux:
    - Ubuntu:
        ```bash
        sudo apt install openssh-client
        ```
    - Fedora:
        ```bash
        sudo dnf install openssh-client
        ```
- [Windows 11 Installation Guide](https://geekrewind.com/how-to-install-openssh-client-in-windows-11/)

### Register to Hetzner and create API key
 1. Register on Hetzner:
   - To avoid linking any information regarding payment method to the account select 'PayPal'
 2. Create an API key for a Project by clicking: `<your Project>` > `security` > `API tokens` > `Generate API token`
 3. Save the API key in a secure location!

### Export secrets to environment variables
Important secrets:
 - API key from Hetzner [[only with sufficient authorization](https://console.hetzner.com/projects/10372312/security/tokens)]
 - Secret from HDM's DNS server [[only with sufficient authorization](https://moodle.hdm-stuttgart.de/pluginfile.php/610375/mod_folder/content/0/g8.txt?forcedownload=1)]


Since Terraform uses these secret keys to authenticate itself to various providers, we need a secure place to store these keys so Terraform can access them without accidentally pushing them to the repository.

There are three approaches to this:
 1. Copy secrets inside the file `exercises/env.secrets`:
    ```bash
    export TF_VAR_hcloud_token=add_your_provider_token
    export TF_VAR_dns_secret=add_your_ds_server_secret
    ```
    Remember to always "source" the secrets when opening a new shell:
    ```
    source env.secrets

    # or more likely if you already are inside a directory of an exercise:

    source ../env.secrets
    ```
 2. Export the secrets as environment variables by executing these commands in the shell (for every shell session)
    ```bash
    export TF_VAR_hcloud_token=add_your_provider_token
    export TF_VAR_dns_secret=add_your_ds_server_secret
    ```
 3. Adding these lines into your shell script (.bashrc, .zshrc or similar):
    ```bash
    export TF_VAR_hcloud_token=add_your_provider_token
    export TF_VAR_dns_secret=add_your_ds_server_secret
    ```

## Usage
### Terraform exercises
It is recommended to clone this [repository](https://gitlab.mi.hdm-stuttgart.de/jb321/infra-tastic) locally by downloading it as a `.zip` or by executing the following command in the terminal:
```bash
# via SSH
git clone git@gitlab.mi.hdm-stuttgart.de:jb321/infra-tastic.git

# or via HTTPS
git clone https://gitlab.mi.hdm-stuttgart.de/jb321/infra-tastic.git
```
To deploy a Terraform setup, first change the directory to the respective exercise:
```bash
cd exercises/ex<number of desired exercise (13-29)>
```

To start the deployment, first initialize the Terraform project and then apply the configuration:
```bash
terraform init
terraform apply 
```
When executing `terraform apply` it is always necessary to confirm with `yes` in the console.

### Documentation (mkdocs)
The documentation is publicly hosted [here](https://infra.julianeliasbeck.de).

But it can also be hosted or build locally like this:
```bash
cd docu

mkdocs build # builds http files into build/ directory
mkdocs serve # opens local webserver on port 8000
```

## Project layout

    infra-tastic
    │
    ├── docu
    │   ├── docs
    │   │   ├── Exercises
    │   │   │   ├── Ex13.md
    │   │   │   ├── ...
    │   │   │   └── Ex29.md
    │   │   │   
    │   │   ├── challenges_issues
    │   │   |   ├── remote-exec_timeout.md
    │   │   |   └── seperate_ip-error.md
    │   │   |   
    │   │   ├── glossary.md
    │   │   └── index.md
    │   │
    │   └── mkdocs.yml
    │
    ├── exercises
    │   ├── ex13
    │   ├── ...
    │   ├── ex29
    │   ├── modules
    │   └── ssh
    │   
    └── README.md