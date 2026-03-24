# Задание 2: Ansible для web-a и web-b

В этой папке находится отдельное решение для задания 2:

- `inventory/hosts.yml` с хостами `web-a` и `web-b`
- `playbooks/install_nginx.yml` для установки и проверки `nginx`
- `templates/index.html.j2` для тестовой страницы
- `logs/` для логов запуска
- `screenshots/` для скриншотов результата

## Запуск

```bash
cd task2_ansible
ANSIBLE_CONFIG=./ansible.cfg ansible-playbook playbooks/install_nginx.yml
```

## Что делает playbook

- подключается к `web-a` и `web-b` через bastion host
- устанавливает `nginx`
- включает и запускает сервис
- размещает тестовую страницу
- проверяет ответ `http://127.0.0.1` на каждой ВМ

## Скриншоты

Из этой среды я могу сохранить только текстовые артефакты выполнения. Для отчета положите сюда:

- `screenshots/cloud-vms.png` или `screenshots/cloud-vms.jpg` со списком ВМ в Yandex Cloud
- `screenshots/ansible-playbook.png` или `screenshots/ansible-playbook.jpg` с успешным выполнением playbook

