import os
import sys
import time
import subprocess
from pathlib import Path

import httpx
from dotenv import load_dotenv
from prefect import flow, task, get_run_logger


PROJECT_ROOT = Path(__file__).resolve().parents[1]

load_dotenv(PROJECT_ROOT / ".env", override=True)

AIRBYTE_API_URL = os.environ["AIRBYTE_API_URL"]
AIRBYTE_CONNECTION_ID = os.environ["AIRBYTE_CONNECTION_ID"]
DBT_PROJECT_DIR = os.environ["DBT_PROJECT_DIR"]
DBT_PROFILES_DIR = os.environ["DBT_PROFILES_DIR"]


def get_airbyte_token():
    response = httpx.post(
        f"{AIRBYTE_API_URL}/applications/token",
        json={
            "client_id": os.environ["AIRBYTE_CLIENT_ID"],
            "client_secret": os.environ["AIRBYTE_CLIENT_SECRET"],
            "grant_type": "client_credentials"
        },
        timeout=30
    )

    response.raise_for_status()

    data = response.json()
    return data["access_token"]


@task(name="Trigger Airbyte Sync", retries=0)
def trigger_airbyte_sync():
    logger = get_run_logger()

    token = get_airbyte_token()

    response = httpx.post(
        f"{AIRBYTE_API_URL}/jobs",
        headers={
            "Authorization": f"Bearer {token}"
        },
        json={
            "connectionId": AIRBYTE_CONNECTION_ID,
            "jobType": "sync"
        },
        timeout=60
    )

    response.raise_for_status()

    job_id = response.json()["jobId"]

    logger.info(f"Airbyte job iniciado: {job_id}")

    return job_id


@task(name="Wait for Airbyte Sync", retries=0)
def wait_for_airbyte_sync(
    job_id,
    poll_interval=15,
    timeout_seconds=3600
):
    logger = get_run_logger()

    start = time.monotonic()
    token = get_airbyte_token()
    token_time = time.monotonic()

    while time.monotonic() - start < timeout_seconds:

        if time.monotonic() - token_time >= 720:
            token = get_airbyte_token()
            token_time = time.monotonic()
            logger.info("Token de Airbyte renovado")

        response = httpx.get(
            f"{AIRBYTE_API_URL}/jobs/{job_id}",
            headers={
                "Authorization": f"Bearer {token}"
            },
            timeout=30
        )

        response.raise_for_status()

        job = response.json()
        status = str(job.get("status", "")).lower()

        logger.info(
            f"Airbyte job {job_id}: {status}"
        )

        if status == "succeeded":
            logger.info("Sincronizacion exitosa")
            return job_id

        if status in {
            "failed",
            "cancelled",
            "canceled",
            "incomplete"
        }:
            raise RuntimeError(
                f"Airbyte termino con estado: {status}"
            )

        time.sleep(poll_interval)

    raise TimeoutError(
        "Tiempo maximo de espera superado. "
        "Verificar el trabajo en Airbyte."
    )


@task(name="Run dbt Build", retries=0)
def run_dbt_build(dbt_select=None):
    logger = get_run_logger()

    if not os.environ.get("motherduck_token"):
        raise RuntimeError("Token MotherDuck no disponible")

    dbt_executable = (
        Path(sys.executable).parent / "dbt"
    )

    command = [
        str(dbt_executable),
        "build",
        "--project-dir", DBT_PROJECT_DIR,
        "--profiles-dir", DBT_PROFILES_DIR
    ]

    if dbt_select:
        command.extend(["--select", dbt_select])

    logger.info("Iniciando dbt build")

    with subprocess.Popen(
        command,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        stdin=subprocess.DEVNULL,
        text=True,
        env=os.environ.copy()
    ) as process:

        for line in process.stdout:
            logger.info(line.rstrip())

        return_code = process.wait()

    if return_code != 0:
        raise RuntimeError(
            f"dbt build fallo: codigo {return_code}"
        )

    logger.info("dbt build completado correctamente")


@flow(
    name="Ecommerce ELT Pipeline",
    log_prints=True
)
def ecommerce_elt_pipeline(
    run_extract=True,
    dbt_select=None
):
    logger = get_run_logger()

    logger.info("Inicio del pipeline ELT")

    if run_extract:
        job_id = trigger_airbyte_sync()
        wait_for_airbyte_sync(job_id)
    else:
        logger.info("Extraccion omitida por parametro")

    run_dbt_build(dbt_select)

    logger.info("Pipeline ELT completado exitosamente")


if __name__ == "__main__":
    ecommerce_elt_pipeline()
