# Terraform: VPC, 2 web servers, bastion host in Yandex Cloud

Учебная конфигурация разворачивает:

- `VPC`
- `public subnet` для bastion host
- `private subnet` для двух web-серверов
- `NAT gateway` и route table для выхода приватной подсети в интернет
- `security groups`
- `2` виртуальные машины с `nginx`
- `1` bastion host с публичным IP

## Что важно

- Bastion-сервер получает публичный IP и доступен по `SSH`.
- Web-серверы живут в приватной подсети без публичных IP.
- У web-серверов есть исходящий доступ в интернет через `NAT gateway`, поэтому `cloud-init` может установить `nginx`.
- Подключение к web-серверам выполняется через bastion: `ssh -J`.

## Подготовка

1. Установите `Terraform`.
2. Настройте доступ в Yandex Cloud через переменные окружения:

```bash
export YC_TOKEN=$(yc iam create-token)
export YC_CLOUD_ID=<cloud_id>
export YC_FOLDER_ID=<folder_id>
```

3. При необходимости настройте зеркало провайдера в `~/.terraformrc`:

```hcl
provider_installation {
  network_mirror {
    url     = "https://terraform-mirror.yandexcloud.net/"
    include = ["registry.terraform.io/*/*"]
  }
  direct {
    exclude = ["registry.terraform.io/*/*"]
  }
}
```

4. Подготовьте `terraform.tfvars` на основе примера:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Минимально заполните:

- `ssh_public_key`
- `allowed_ssh_cidrs`
- `cloud_id` и `folder_id`, если не хотите использовать переменные окружения

## Запуск

```bash
terraform init
terraform plan
terraform apply
```

После применения Terraform выведет:

- публичный IP bastion-хоста
- приватные IP web-серверов
- готовые команды `ssh`

Проверка web-серверов через bastion:

```bash
ssh ubuntu@<bastion_public_ip>
curl http://<web_private_ip>
```

Или напрямую через jump host:

```bash
ssh -J ubuntu@<bastion_public_ip> ubuntu@<web_private_ip>
```

