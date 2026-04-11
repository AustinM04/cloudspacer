FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt /tmp/
RUN pip install --no-cache-dir -r /tmp/requirements.txt
COPY . .
EXPOSE 5000
CMD ["python", "src/app.py"]