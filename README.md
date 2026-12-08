# Стартовый проект на C для Luckfox Pico Ultra W

`src/main.c` печатает `Hello, world!`. Один Linux-контейнер собирает нативный бинарник x86-64 и ARMv7-бинарник для RV1106 с uClibc и hard-float ABI. Вторая проверка выполняет ARM-бинарник через QEMU с sysroot из SDK.

## Запуск из каталога проекта

На Windows x86-64 установите Docker Desktop с WSL 2 и включите интеграцию с Ubuntu, если запускаете команды из её терминала. На Linux x86-64 установите Docker Engine, CLI, Buildx и плагин Compose. Первой сборке нужен доступ к Docker Hub, Debian, GitHub, PyPI и реестру npm. Компиляторы, Python, Git, Copier, Codex CLI и Specify CLI устанавливаются в образ.

```sh
docker compose build
docker compose run --rm dev cmake --workflow --preset host
docker compose run --rm dev cmake --workflow --preset luckfox-ultra-w
```

Каждая команда CMake конфигурирует проект, собирает его и запускает CTest. Тест сверяет stdout и код завершения. Готовые файлы на ПК — `build/host/app` и `build/luckfox-ultra-w/app`.

В Linux и WSL образ использует UID/GID 1000:1000 по умолчанию. При других значениях запишите результат `id -u` и `id -g` в `.env` как `DEV_UID=...` и `DEV_GID=...` перед сборкой.

## Проверка по SSH на плате

После сборки пресета `luckfox-ultra-w` запустите проверку из Bash на ПК (Linux или WSL). Передайте SSH-имя платы из своего окружения. Пример для имени `luckfox-ultra-w`:

```sh
bash tests/board.sh luckfox-ultra-w
```

Проверьте ключ платы при первом обычном SSH-входе. Скрипт использует сохранённый ключ хоста и настройки OpenSSH текущего пользователя. Программа передаётся в отдельный временный каталог на плате, запускается и удаляется. Скрипт показывает модель из дерева устройств и версию ядра, проверяет код завершения и сравнивает вывод с `tests/hello.stdout`. Имя в SSH-конфигурации выбирает адрес и ключ, а название модели при запуске поступает из прошивки.

## Создание собственного проекта

В корневом каталоге исходного шаблона (с файлом `copier.yml`) соберите образ генератора. Затем перейдите на уровень выше. Пример предполагает, что каталог шаблона называется `Pico_tests`. Точки монтирования одинаковы в PowerShell и Bash.

```sh
docker build --platform linux/amd64 -t luckfox-generator:local container
cd ..
docker run --rm -it --mount "type=bind,source=${PWD},target=/projects" -w /projects luckfox-generator:local copier copy /projects/Pico_tests /projects/my-app
cd my-app
docker compose build
docker compose run --rm dev cmake --workflow --preset luckfox-ultra-w
```

При нестандартных UID/GID добавьте к `docker build` параметры `--build-arg DEV_UID=...` и `--build-arg DEV_GID=...`. Copier спросит имя CMake-проекта. Сгенерированный проект содержит свой Dockerfile, исходники и пресеты. Для сборки достаточно его файлов.

Для обновлений используйте шаблон с тегами Git. Сохраните исходное состояние сгенерированного проекта вместе с `.copier-answers.yml` в Git. Когда у шаблона появится новый тег, из общего родительского каталога выполните:

```sh
docker run --rm -it --mount "type=bind,source=${PWD},target=/projects" -w /projects/my-app luckfox-generator:local copier update
```

Для командной работы можно при генерации заменить `/projects/Pico_tests` на Git URL шаблона. Copier запишет его в файл ответов для дальнейших обновлений.

## Работа с агентом

Откройте проект через **Dev Containers: Reopen in Container** в VS Code или выполните `docker compose run --rm dev bash`. В оболочке запустите `codex` и войдите в свой аккаунт. Именованный том Compose сохраняет домашний каталог Codex между запусками. Проект уже содержит навыки Spec Kit для Codex и правила в `AGENTS.md`. В чате агента доступны `$speckit-specify`, `$speckit-plan`, `$speckit-tasks` и `$speckit-implement`. [Интеграция Spec Kit](https://github.github.io/spec-kit/integrations/codex.html)
