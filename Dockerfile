# flask container

FROM python:3.12-slim

WORKDIR /app

# dependencies 
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# then only the app code (changes often, so it goes last)
COPY app/ app/

ARG BUILD_NUMBER=unknown
ENV BUILD_NUMBER=${BUILD_NUMBER}

EXPOSE 80

CMD ["gunicorn", "--bind", "0.0.0.0:80", "--workers", "2", "app.main:app"]
