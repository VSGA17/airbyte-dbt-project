# Ecommerce ELT Pipeline - Tarea 6

Proyecto academico de Ingenieria de Datos.

Implementacion de un pipeline ELT de extremo a extremo
utilizando el dataset Maven Fuzzy Factory.

## 1. Arquitectura

```mermaid
flowchart LR
    A[MySQL] --> B[Airbyte]
    B --> C[MotherDuck - Raw]
    C --> D[dbt - Staging]
    D --> E[dbt - Marts]
    E --> F[Metabase]
    P[Prefect] -. Orquestacion .-> B
    P -. Orquestacion .-> D
```

## 2. Tecnologias

- MySQL 8.4
- Docker y WSL2
- Airbyte
- MotherDuck
- DuckDB
- dbt Core
- dbt-expectations
- Prefect 3
- Metabase
- Python 3.12

## 3. Dataset

Maven Fuzzy Factory: datos historicos de comercio
electronico, sesiones web, pedidos y productos.

| Tabla | Registros |
|---|---:|
| products | 4 |
| website_sessions | 472871 |
| website_pageviews | 1188124 |
| orders | 32313 |
| order_items | 40025 |
| order_item_refunds | 1731 |
| Total | 1735068 |

Los datos originales no se incluyen en el repositorio.

## 4. Ingestion con Airbyte

- Origen: MySQL.
- Destino: MotherDuck.
- Base de datos: airbyte_curso.
- Esquema raw: main.
- Modalidad: Full Refresh - Overwrite.
- Seis tablas sincronizadas.
- Ejecucion manual y mediante Prefect.

Se utilizo una instancia local de MySQL en Docker
debido a la falta de disponibilidad del servidor
remoto durante el desarrollo.

## 5. Modelado con dbt

### Staging - main_staging

| Modelo | Granularidad |
|---|---|
| stg_sessions | Una fila por sesion |
| stg_orders | Una fila por pedido |
| stg_order_items | Una fila por articulo vendido |

Los modelos staging se materializan como vistas.

### Marts - main_marts

| Modelo | Granularidad |
|---|---|
| fct_daily_sales | Una fila por fecha de sesion |
| fct_channel_performance | Mes, canal, fuente, campana y dispositivo |
| obt_orders_enriched | Una fila por pedido |

Los modelos marts se materializan como tablas.

## 6. Calidad de datos

Se implementaron:

- 52 tests genericos de dbt.
- 6 tests de dbt-expectations.
- 4 singular tests personalizados.
- 62 pruebas de calidad en total.

### Singular tests

- assert_channel_grain
- assert_conversion_rate
- assert_financial_reconciliation
- assert_session_reconciliation

### dbt-expectations

- Validacion de tipos de dispositivo.
- Precios no negativos.
- Costos no negativos.
- Cantidad de articulos igual o superior a uno.
- Tasa de conversion diaria entre 0 y 100.
- Tasa de conversion por canal entre 0 y 100.

### Resultado final

Ejecucion del 8 de diciembre de 2026:

```text
PASS=68 WARN=0 ERROR=0 SKIP=0 TOTAL=68
```

Las 68 operaciones corresponden a seis modelos
y 62 pruebas de calidad.

Tiempo de ejecucion: 25.10 segundos.

## 7. Documentacion

- Modelos documentados: 6 de 6.
- Columnas documentadas: 77 de 77.
- Cobertura documental: 100%.
- Catalogo y DAG generados con dbt docs.

## 8. Orquestacion con Prefect

El flujo Ecommerce ELT Pipeline realiza:

1. Autenticacion mediante la API de Airbyte.
2. Inicio de la sincronizacion MySQL-MotherDuck.
3. Verificacion periodica del estado del job.
4. Ejecucion de dbt build tras una sincronizacion exitosa.
5. Registro de resultados y errores.

La ejecucion integral fue completada exitosamente
en aproximadamente 10 minutos y 30 segundos.

La integracion con dbt utiliza subprocess y verifica
el codigo de salida del comando.

La ejecucion integral inicial incluyo 56 pruebas.
Posteriormente se incorporaron seis pruebas adicionales
de dbt-expectations, verificadas mediante dbt build.

## 9. Dashboard Metabase

Dashboard: Ecommerce - Tarea 6.

Ocho visualizaciones:

1. Total de pedidos.
2. Ingresos brutos.
3. Margen bruto.
4. Valor promedio por pedido.
5. Evolucion mensual de ingresos y margen.
6. Ingresos por producto principal.
7. Evolucion de la tasa de conversion.
8. Rendimiento por canal de adquisicion.

Filtros globales:

- Periodo.
- Canal de adquisicion.

Ambos filtros fueron comprobados individualmente
y de forma combinada.

### Resultados generales

| Indicador | Resultado |
|---|---:|
| Pedidos | 32313 |
| Ingresos brutos USD | 1938509.75 |
| Costos USD | 722370.25 |
| Margen bruto USD | 1216139.50 |
| Valor promedio por pedido USD | 59.99 |

## 10. Reproduccion del proyecto

### Requisitos previos

- Python 3.12.
- Docker.
- MySQL con el dataset Maven Fuzzy Factory.
- Airbyte configurado.
- Cuenta y token de MotherDuck.
- Metabase con soporte DuckDB/MotherDuck.

### Entorno Python

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### Configuracion

```bash
cp .env.example .env
chmod 600 .env

cp dbt/profiles/profiles.example.yml \
   dbt/profiles/profiles.yml
```

Completar las credenciales, identificadores y rutas
del archivo .env.

Preparar MySQL mediante los scripts de mysql/.
Los CSV originales deben obtenerse por separado
y ubicarse en las rutas requeridas para la carga.

Configurar manualmente la conexion de Airbyte
y sincronizar las seis tablas con MotherDuck.

### dbt

```bash
set -a
source .env
set +a

dbt deps --project-dir dbt

dbt build \
  --project-dir dbt \
  --profiles-dir dbt/profiles

dbt docs generate \
  --project-dir dbt \
  --profiles-dir dbt/profiles
```

### Prefect

En una terminal:

```bash
source .venv/bin/activate
prefect server start --host 127.0.0.1 --port 4200
```

En otra terminal:

```bash
source .venv/bin/activate
export PREFECT_API_URL=http://127.0.0.1:4200/api
python prefect/elt_pipeline.py
```

Interfaz Prefect: http://localhost:4200

### Metabase

Configurar una conexion DuckDB/MotherDuck con acceso
de lectura a airbyte_curso y construir el dashboard
utilizando los modelos analiticos.

La configuracion del dashboard se realizo
manualmente mediante la interfaz de Metabase.

## 11. Decisiones y limitaciones

- Los ingresos analizados son brutos, sin deducir
  devoluciones.
- Los indicadores temporales del dashboard utilizan
  la fecha de inicio de sesion.
- La conversion se calcula utilizando sesiones
  distintas que generaron al menos un pedido.
- Los ingresos por producto se atribuyen al producto
  principal del pedido.
- La clasificacion de canales utiliza reglas basadas
  en UTM y referencia web.
- Las tablas de devoluciones y paginas visitadas se
  sincronizan y validan, pero no participan en los
  modelos analiticos actuales.
- La configuracion de Airbyte y Metabase requiere
  pasos manuales.

## 12. Seguridad

Las credenciales reales se almacenan en un archivo
.env local, excluido del control de versiones.

No se publican tokens, contrasenas, entornos virtuales,
datos originales ni perfiles locales.

Se incluye .env.example como plantilla de configuracion.

## 13. Evidencias

El directorio docs/ contiene registros de ejecucion,
validaciones y evidencias del proyecto.

## 14. Conclusion

El proyecto demuestra la integracion de herramientas
de ingestion, almacenamiento analitico, transformacion,
calidad de datos, orquestacion y visualizacion dentro
de una arquitectura ELT reproducible.

## 15. Evidencias de ejecucion

- [Sincronizacion Airbyte](docs/screenshots/10_airbyte_prefect_sync.png)
- [Pipeline Prefect exitoso](docs/screenshots/08_prefect_full_pipeline.png)
- [Logs de Prefect](docs/screenshots/09_prefect_full_logs.png)
- [DAG de dbt](docs/screenshots/11_dbt_dag_final.png)
- [Linaje de stg_orders](docs/screenshots/12_dbt_documentation.png)
- [Resultado final dbt build](docs/dbt_build_final.txt)
- [Dashboard Metabase](docs/screenshots/14_metabase_dashboard.png)
- [Filtro de canal](docs/screenshots/15_metabase_channel_filter.png)
- [Filtros combinados](docs/screenshots/16_metabase_combined_filters.png)

### Pipeline Prefect

![Prefect](docs/screenshots/08_prefect_full_pipeline.png)

### DAG de dbt

![DAG](docs/screenshots/11_dbt_dag_final.png)

### Dashboard Metabase

![Dashboard](docs/screenshots/14_metabase_dashboard.png)
