# 1. Start from a small Python image
FROM python:3.12-slim

# 2. Work inside /app in the container
WORKDIR /app

# 3. Install dependencies
COPY requirements.txt .
RUN pip install -r requirements.txt

# 4. Copy the app code
COPY app.py .

# 5. Command to start the app
CMD ["python", "app.py"]