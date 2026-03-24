# Отчет по заданию 2

Дата проверки: `2026-03-24`

## Цель

Подключиться с помощью `Ansible` к серверам `web-a` и `web-b` через `bastion` и установить на них `nginx`.

## Использованные хосты

- `bastion`: `93.77.189.255`
- `web-a`: `10.10.20.15` (`yc-demo-web-1`)
- `web-b`: `10.10.20.32` (`yc-demo-web-2`)

## Файлы решения

- `ansible.cfg`
- `inventory/hosts.yml`
- `playbooks/install_nginx.yml`
- `templates/index.html.j2`

## Команды проверки

Проверка связности:

```bash
ANSIBLE_CONFIG=task2_ansible/ansible.cfg \
ANSIBLE_LOCAL_TEMP=/tmp/ansible-local \
ANSIBLE_REMOTE_TEMP=/tmp/ansible-remote \
ansible webservers -m ansible.builtin.ping
```

Запуск playbook:

```bash
ANSIBLE_CONFIG=task2_ansible/ansible.cfg \
ANSIBLE_LOCAL_TEMP=/tmp/ansible-local \
ANSIBLE_REMOTE_TEMP=/tmp/ansible-remote \
ansible-playbook task2_ansible/playbooks/install_nginx.yml
```

## Результаты

- `ansible ping` успешно прошел для `web-a` и `web-b`
- первый запуск `ansible-playbook`: `ok=8 changed=2 unreachable=0 failed=0`
- повторный запуск `ansible-playbook`: `ok=7 changed=0 unreachable=0 failed=0`
- `nginx` отвечает локально на обеих ВМ, проверка выполнена задачей `uri`
- дополнительная HTTP-проверка показала страницы с заголовками `web-a` и `web-b`

## Логи

- `logs/ansible-ping.log`
- `logs/ansible-playbook.log`
- `logs/ansible-playbook-idempotent.log`
- `logs/http-check.log`

## Скриншоты

Автоматически из терминальной среды я не могу снять GUI-скриншоты консоли Yandex Cloud. Для сдачи добавьте в папку `screenshots/`:

- скриншот списка ВМ в Yandex Cloud
- скриншот успешного запуска `ansible-playbook`
