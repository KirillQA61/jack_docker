FROM python:3.11.13-alpine3.22

WORKDIR /usr/workspace

COPY ./ /usr/workspace

RUN pip install -r requirements.txt

CMD ["python", "code.py"]

# Образ для UI
FROM python:3.13-alpine3.20

# Установка Chrome
RUN apk update
RUN apk add --no-cache chromium chromium-chromedriver

# Установка зависимостей для Chrome
RUN wget -q -O /etc/apk/keys/sgerrand.rsa.pub https://alpine-pkgs.sgerrand.com/sgerrand.rsa.pub
RUN wget https://github.com/sgerrand/alpine-pkg-glibc/releases/download/2.30-r0/glibc-2.30-r0.apk
RUN wget https://github.com/sgerrand/alpine-pkg-glibc/releases/download/2.30-r0/glibc-bin-2.30-r0.apk

# Установка Allure
RUN apk update && \
    apk add openjdk11-jre curl tar && \
    curl -o allure-2.13.8.tgz -Ls https://repo.maven.apache.org/maven2/io/qameta/allure/allure-commandline/2.13.8/allure-commandline-2.13.8.tgz && \
    tar -zxvf allure-2.13.8.tgz -C /opt/ && \
    ln -s /opt/allure-2.13.8/bin/allure /usr/bin/allure && \
    rm allure-2.13.8.tgz

WORKDIR /usr/workspace
COPY ./requirements.txt /usr/workspace
RUN pip install -r requirements.txt

# Опции для драйвера прописать в conftest
options.add_argument("--headless")  # Запускает браузер в режиме без графического интерфейса (удобно для серверов)
options.add_argument("--no-sandbox")  # Отключает режим песочницы для предотвращения проблем с правами доступа
options.add_argument("--disable-dev-shm-usage")  # Отключает использование общей памяти /dev/shm (для Docker и серверных сред)
options.add_argument("--disable-gpu")  # Отключает GPU, необходимое для headless-режима на некоторых системах
options.add_argument("--window-size=1920,1080")  # Устанавливает фиксированный размер окна браузера \

# Образ для API тестов \
FROM python:3.13-alpine3.20

# Установка Allure
RUN apk update && \
    apk add openjdk11-jre curl tar && \
    curl -o allure-2.13.8.tgz -Ls https://repo.maven.apache.org/maven2/io/qameta/allure/allure-commandline/2.13.8/allure-commandline-2.13.8.tgz && \
    tar -zxvf allure-2.13.8.tgz -C /opt/ && \
    ln -s /opt/allure-2.13.8/bin/allure /usr/bin/allure && \
    rm allure-2.13.8.tgz

WORKDIR /usr/workspace
COPY ./requirements.txt /usr/workspace
RUN pip install -r requirements.txt

# PYTHONPATH указывает Python искать модули в корневой директории проекта (/usr/workspace),
# что позволяет импортировать модули config, services, utils и другие.
ENV PYTHONPATH=/usr/workspace