FROM python:3.12-slim
ENV PYTHON_DOTENV_DISABLED=1 PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /suite
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt && pip check && chown 10001:10001 /suite
COPY configs.py pytest.ini ./
COPY API ./API
USER 10001:10001
ENTRYPOINT ["python", "-m", "pytest", "-p", "no:cacheprovider"]
CMD ["-o", "addopts=", "--collect-only", "-qq", "API/TEST"]
