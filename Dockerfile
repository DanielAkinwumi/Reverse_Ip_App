FROM python:3.11-slim
WORKDIR /app


# Install runtime deps
COPY app/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt


# Copy app
COPY app/ /app/


EXPOSE 8000
CMD ["python", "-m", "gunicorn", "-w", "2", "-b", "0.0.0.0:8000", "main:app"]