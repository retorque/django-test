FROM python:3.13-alpine3.22 AS builder
LABEL authors="retorque"

RUN apk update && apk add --no-cache git gcc musl-dev mariadb-dev mariadb-connector-c-dev pkgconfig

RUN mkdir /app
WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN pip install --upgrade pip

# Copy the Django project  and install dependencies
COPY requirements.txt  /app/
RUN pip install --no-cache-dir -r requirements.txt
COPY . /app/


FROM python:3.13-alpine3.22

RUN mkdir /app
RUN addgroup -S appgroup
RUN adduser -S appuser -G appgroup -h /app
RUN chown -R appuser:appgroup /app

COPY --from=builder /usr/local/lib/python3.13/site-packages/ /usr/local/lib/python3.13/site-packages/
COPY --from=builder /usr/local/bin/ /usr/local/bin/
WORKDIR /app
COPY app/ /app/
COPY --chown=appuser:appuser . .

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Switch to non-root user
USER appuser

EXPOSE 8000
# Start app using Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "helloworld.wsgi:application"]
