FROM python:3.12-slim-bookworm

WORKDIR /app
RUN useradd --create-home --uid 10001 logsum \
    && mkdir /out \
    && chown logsum:logsum /out
COPY logsum.py /app/logsum.py
USER logsum
ENTRYPOINT ["python", "/app/logsum.py"]
