from app.workers.celery_app import celery_app


@celery_app.task(name="worker.healthcheck")
def healthcheck() -> dict[str, str]:
    return {"status": "ok"}
