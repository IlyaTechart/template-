# C starter project for the Luckfox Pico Ultra W

Use this template to write a C program on your computer and run it on a Luckfox Pico Ultra W. Start with the included `Hello, world!` example. You can test it on your computer, then build the ARM version and run it in QEMU, which emulates the board’s processor. Both checks work with the board unplugged. When you’re ready, replace the example with your own code in `src/main.c`.

Docker provides the compiler and the Luckfox libraries. Your source files and the programs you build stay in your project folder. The finished application runs on Linux already installed on the board. To use the template with a different board, configure the compiler and libraries for that board.

## Стартовый проект на C для Luckfox Pico Ultra W

Этот шаблон нужен, чтобы написать программу для платы и собрать её на обычном компьютере. В качестве первого примера программа печатает `Hello, world!`. Вы можете собрать её, проверить и только потом заменить пример своим кодом. Для первых двух проверок плата может лежать в коробке.

Все инструменты сборки упакованы в Docker — готовое рабочее окружение с компилятором и библиотеками Luckfox. Исходники и результаты сборки остаются в обычной папке на вашем компьютере. Шаблон создаёт **приложение для уже установленного Linux на плате**. Подключение другой модели или другого производителя потребует настройки подходящего компилятора и библиотек.

## 1. Что установить на компьютер

| Где работаете | Что понадобится |
|---|---|
| Windows x86-64 | Git для Windows и Docker Desktop в режиме Linux-контейнеров. Откройте PowerShell. Для Docker Desktop подойдёт WSL 2. |
| Ubuntu в WSL 2 | Git в Ubuntu и Docker Desktop на Windows. В настройках Docker Desktop включите интеграцию с вашим дистрибутивом в **Resources → WSL Integration**. Откройте терминал Ubuntu. |
| Linux x86-64 | Git, Docker Engine, Docker CLI, Buildx и плагин Compose. Откройте терминал. |

На Windows запустите Docker Desktop и дождитесь готовности. Выполните три команды по очереди:

```sh
git --version
docker version
docker compose version
```

У команды `docker version` должны появиться разделы **Client** и **Server**. Если виден только Client и сообщение о невозможности подключения, запустите Docker и повторите проверку. Для первой сборки нужен интернет. [Установка Git](https://git-scm.com/downloads) · [Установка Docker](https://docs.docker.com/get-started/get-docker/)

## 2. Первый запуск без платы

Откройте терминал в папке, где храните проекты. Выполните:

```sh
git clone https://github.com/IlyaTechart/template-.git luckfox-template
cd luckfox-template
docker compose build
```

Первая сборка скачивает инструменты и может занять несколько минут. В Linux и WSL по умолчанию используется пользователь с UID и GID 1000. Если `id -u` или `id -g` показывает другое число, перед сборкой создайте в этой папке файл `.env` и задайте `DEV_UID` и `DEV_GID` на отдельных строках со своими значениями.

Теперь соберите программу и посмотрите её вывод:

```sh
docker compose run --rm dev cmake --workflow --preset host
docker compose run --rm dev ./build/host/app
```

Первая команда собирает программу для Linux на компьютере и запускает тест. В конце вы увидите `100% tests passed`. Вторая запускает саму программу. Она напечатает **Hello, world!**

## 3. Собрать ту же программу для платы

Из той же папки выполните:

```sh
docker compose run --rm dev cmake --workflow --preset luckfox-ultra-w
```

Готовая программа для платы появится в **`build/luckfox-ultra-w/app`**. Тест запустит этот ARM-файл в QEMU — программе, которая имитирует процессор платы. Признак успеха тот же: `100% tests passed`.

## 4. Начать собственный проект

Для знакомства достаточно шагов выше. Когда понадобится отдельный проект, используйте **Copier**. Он создаст новую папку с исходниками, настройками сборки и инструкциями для ИИ-агента. Пример ниже создаёт папку `my-app` рядом с `luckfox-template`.

Начните **из папки `luckfox-template`**. Эти команды подходят для Bash и PowerShell:

```sh
docker build --platform linux/amd64 -t luckfox-generator:local container
cd ..
docker run --rm -it --mount "type=bind,source=${PWD},target=/projects" -w /projects luckfox-generator:local copier copy https://github.com/IlyaTechart/template-.git my-app
cd my-app
docker compose build
docker compose run --rm dev cmake --workflow --preset luckfox-ultra-w
```

Когда Copier спросит имя CMake-проекта, введите, например, `my_app`. Для нестандартных UID/GID добавьте в команду `docker build` параметры `--build-arg DEV_UID=...` и `--build-arg DEV_GID=...`, а в новой папке создайте свой `.env`.

**Где писать код:** откройте `my-app/src/main.c`. Попробуйте заменить `Hello, world!` на `Hello, Luckfox!`. В файле `tests/hello.stdout` запишите ту же новую строку с переводом строки в конце: это образец, с которым тест сравнивает вывод программы. Снова выполните команду сборки из папки `my-app`.

Чтобы сохранить проект у себя, выполните из `my-app`:

```sh
git init
git add .
git commit -m "Создать приложение из шаблона Luckfox"
```

Сохраните в Git и файл `.copier-answers.yml` — он помнит источник и версию шаблона. Когда в шаблоне выйдет новый тег, зафиксируйте свои изменения и из папки приложения выполните `docker compose run --rm dev copier update`. После обновления посмотрите изменения через `git diff` и повторите сборку.

## 5. Проверить программу на настоящей плате

На Luckfox должна быть запущена совместимая система Linux для RV1106 с uClibc и работающим SSH. Сначала убедитесь, что можете войти на плату из терминала. Например, если у неё USB-адрес `172.32.0.93` и пользователь `root`:

```sh
ssh root@172.32.0.93
```

При первом входе сверьте отпечаток SSH-ключа с платой. После успешного подключения введите `exit`, чтобы вернуться на компьютер. В **Bash на Linux или в WSL**, из папки проекта с уже собранной ARM-программой, выполните:

```sh
bash tests/board.sh root@172.32.0.93
```

Можно подставить своё SSH-имя, например `luckfox-ultra-w`. Используйте то же окружение, из которого проверяли SSH-вход. Скрипт покажет модель из дерева устройств и версию ядра, передаст программу во временную папку на плате, запустит её и удалит временную копию. Сообщение **Board test passed** означает, что программа на плате вернула код 0 и напечатала ожидаемую строку.

## Что ещё есть в шаблоне

- **VS Code.** С расширением Dev Containers откройте папку проекта и выберите команду **Dev Containers: Reopen in Container**. Редактор получит доступ к тем же инструментам, что и сборка из терминала.
- **Codex и Spec Kit.** Выполните `docker compose run --rm dev bash`, затем `codex` и войдите в свою учётную запись. Агент прочитает правила из `AGENTS.md`. Для крупной задачи в его чате можно начать с `$speckit-specify` (описать результат), затем использовать `$speckit-plan` (составить план) и `$speckit-tasks` (разбить на задачи). Для первой сборки достаточно разделов 1–3.
- **Проверка шаблона на GitHub.** После изменения репозитория GitHub Actions создаёт чистый проект через Copier и проверяет обе сборки. Результаты видны во вкладке [Actions](https://github.com/IlyaTechart/template-/actions).
