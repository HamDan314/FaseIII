# Pin this base to a verified digest and scan it before a production promotion.
ARG PYTHON_IMAGE=python:3.12-slim-bookworm
FROM ${PYTHON_IMAGE}
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
RUN groupadd --gid 10001 chatbot && useradd --uid 10001 --gid chatbot --no-create-home chatbot
COPY --chown=10001:10001 chatbot/ chatbot/
COPY --chown=10001:10001 data/faq.json data/faq.json
COPY --chown=10001:10001 prompts/ prompts/
COPY --chown=10001:10001 models/ models/
COPY --chown=10001:10001 config.json config.json
USER 10001:10001
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --start-period=10s CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/ready',timeout=2)"
CMD ["python","-m","chatbot.server","--bind","0.0.0.0","--root","/app","--port","8080","--release","container-local"]
