# lab5-iac

Лабораторна робота № 5 курсу «Основи DevOps»: інфраструктура як код (Terraform) і управління секретами (HashiCorp Vault).

| Каталог | Зміст |
|---|---|
| `part1/` | політика Vault `myapp` і Deployment `myapp` (nginx) з анотаціями Vault Agent Injector |
| `part2/` | базова конфігурація Terraform: `aws_instance`, вихід `public_ip` |
| `part3/` | власні модулі `modules/vpc` і `modules/ec2`, середовище `environments/dev` |
| `part4/backend-setup/` | S3-бакет для стану (versioning, SSE AES256) і таблиця DynamoDB `terraform-locks` |
| `part4/app/` | віддалений стан `backend "s3"` з блокуванням через DynamoDB і робочі простори dev/staging/prod |

## Середовище

- Vault: Helm-чарт `hashicorp/vault` у dev-режимі в кластері minikube, KV v2, метод автентифікації `kubernetes`.
- AWS: [LocalStack](https://github.com/localstack/localstack) Community 4.12 у Docker на `localhost:4566`.
  Реальний обліковий запис AWS не використовується, тому витрат немає. Ключі `test`/`test` у блоках
  `provider` і `backend` є фіктивними значеннями LocalStack, а не обліковими даними.
- Terraform 1.17.3, провайдер `hashicorp/aws` 5.100.0.

## Відмінності від методички

- Замість `t2.micro`/`t3.*` використано типи `m5.*`. Для типів сімейства T провайдер після створення
  інстансу читає `DescribeInstanceCreditSpecifications`, а LocalStack 4.12 повертає в цій відповіді
  `nextToken="string"`, через що провайдер нескінченно запитує наступні сторінки і `apply` не завершується.
- На бакеті стану ввімкнено `force_destroy = true`, щоб `terraform destroy` видаляв бакет разом з усіма версіями стану.
- Terraform 1.17 позначає параметр `dynamodb_table` як застарілий (рекомендовано `use_lockfile`);
  у роботі, як і в методичці, використано класичну схему з DynamoDB.

## Основні команди

```bash
# частина 2
cd part2 && terraform init && terraform plan -out=tfplan && terraform apply tfplan
terraform output public_ip && terraform destroy -auto-approve

# частина 3 (лише plan, як у методичці)
cd part3/environments/dev && terraform init && terraform plan

# частина 4
cd part4/backend-setup && terraform init && terraform apply -auto-approve
cd ../app && terraform init -migrate-state
terraform workspace new dev && terraform apply -auto-approve
```

Файли стану (`*.tfstate`), збережені плани і каталоги `.terraform/` у репозиторій не потрапляють (`.gitignore`);
файли `.terraform.lock.hcl` закомічено, щоб версії провайдерів були однаковими.

Індивідуальне завдання (етап 4 проєкту TaxiLive) виконано в репозиторіях
[taxilive](https://github.com/Timulichka/taxilive) і
[taxilive-gitops](https://github.com/Timulichka/taxilive-gitops).
