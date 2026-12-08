# Proyecto de Ingeniería de Datos — Airbyte, MotherDuck y dbt

## 1. Objetivo

Desarrollar un pipeline de ingeniería de datos que permita extraer, cargar y transformar información proveniente de dos APIs mediante una arquitectura ELT (Extract, Load, Transform).

## 2. Tecnologías utilizadas

- Airbyte: extracción y carga de datos.
- PokeAPI: fuente de datos sobre Pokémon.
- OpenWeather API: fuente de datos meteorológicos.
- MotherDuck: almacenamiento y procesamiento analítico.
- dbt Core 1.12.8: transformación y documentación de datos.
- dbt-duckdb 1.11.1: adaptador de conexión.
- Python 3.12.3.
- Ubuntu mediante WSL2.
- Git y GitHub: control de versiones.

## 3. Arquitectura

El proyecto implementa tres capas de transformación:

| Capa | Modelo | Materialización |
|---|---|---|
| Staging | stg_pokemon | View |
| Staging | stg_openweather | View |
| Intermediate | int_pokemon_stats | View |
| Mart | mart_pokemon_stats | Table |
| Mart | mart_weather | Table |

La capa staging realiza la limpieza, estandarización y conversión de tipos de datos.

La capa intermediate descompone las estadísticas anidadas de Pokémon y convierte las unidades de medida.

La capa marts proporciona tablas analíticas desnormalizadas mediante el enfoque One Big Table (OBT).

Las dos fuentes se procesan de manera independiente, debido a que no existe una relación semántica que justifique su integración.

## 4. Configuración

La base de datos utilizada es `airbyte_curso`, alojada en MotherDuck.

Los datos originales se encuentran en el esquema `main`, mientras que los modelos generados por dbt se almacenan en el esquema `dbt_dev`.

La autenticación se realiza mediante una variable de entorno denominada `motherduck_token`. Las credenciales no se incluyen en el repositorio.

## 5. Ejecución

Con el entorno virtual activado, el adaptador instalado, el perfil de dbt configurado y las fuentes disponibles en MotherDuck:

```bash
dbt debug
dbt run
dbt docs generate
dbt docs serve --port 8081 --no-browser
```

## 6. Resultados

La ejecución integral del proyecto finalizó correctamente:

- Modelos ejecutados: 5.
- Vistas creadas: 3.
- Tablas analíticas creadas: 2.
- Errores: 0.
- Advertencias de ejecución: 0.
- Tiempo de ejecución: 7,45 segundos.

## 7. Diagrama de dependencias (DAG)

El siguiente gráfico fue generado automáticamente mediante dbt Docs.

![DAG del proyecto dbt](docs/dag_tarea_4.png)

## 8. Limitaciones

Los datos corresponden a una muestra de un Pokémon y una observación meteorológica. El alcance del proyecto es demostrar el funcionamiento de la arquitectura ELT y las capacidades de transformación de dbt, no realizar un análisis estadístico representativo.

---

## Tarea 5 - Calidad y documentacion de datos

### Dependencias

Se incorporo el paquete dbt-expectations para implementar
pruebas avanzadas de calidad de datos.

- dbt Core: 1.12.8
- dbt-duckdb: 1.11.1
- dbt-expectations: 0.10.10
- dbt-date: 0.21.0

Las dependencias se encuentran definidas en packages.yml
y package-lock.yml.

### Pruebas de calidad

Se implementaron 41 pruebas de calidad:

| Tipo de prueba | Cantidad |
|---|---:|
| Tests genericos | 27 |
| Tests dbt-expectations | 12 |
| Tests singulares personalizados | 2 |
| Total | 41 |

Los controles incluyen:

- Unicidad de identificadores.
- Ausencia de valores nulos en campos obligatorios.
- Integridad referencial.
- Validacion de valores permitidos.
- Validacion de rangos numericos.
- Unicidad de claves compuestas.
- Consistencia de indicadores calculados.

### Tests singulares personalizados

1. assert_pokemon_stats_consistency.sql:
   verifica la cantidad de estadisticas individuales
   y la consistencia de su suma y promedio.

2. assert_weather_temperature_consistency.sql:
   verifica la coherencia entre las temperaturas
   minima, observada y maxima reportadas.

### Documentacion

Los cinco modelos cuentan con descripciones y
documentacion de todas sus columnas.

| Modelo | Columnas documentadas |
|---|---:|
| stg_pokemon | 12/12 |
| stg_openweather | 18/18 |
| int_pokemon_stats | 9/9 |
| mart_pokemon_stats | 16/16 |
| mart_weather | 22/22 |
| Total | 77/77 |

Cobertura de documentacion: 100%.

### Ejecucion del proyecto

Instalar dependencias:

```bash
dbt deps
```

Construir los modelos y ejecutar todas las pruebas:

```bash
dbt build
```

Generar y visualizar la documentacion:

```bash
dbt docs generate
dbt docs serve --port 8080
```

### Resultados

Ejecucion realizada el 8 de diciembre de 2026:

- Modelos construidos: 5.
- Pruebas aprobadas: 41.
- Ejecuciones exitosas: 46.
- Errores: 0.
- Advertencias: 0.
- Ejecuciones omitidas: 0.
- Tiempo de ejecucion: 18,21 segundos.

### Evidencias

#### Ejecucion exitosa de dbt build

![Resultado dbt build](docs/dbt_build_tarea_5.png)

#### DAG actualizado

![DAG Tarea 5](docs/dag_tarea_5.png)

### Limitaciones

El proyecto utiliza un conjunto reducido de registros
para demostrar el funcionamiento de la arquitectura,
las transformaciones y los controles de calidad.

Los resultados exitosos acreditan el funcionamiento
de las pruebas sobre los datos disponibles, pero no
constituyen una validacion exhaustiva de todos los
posibles escenarios de calidad de datos.

---

## Tarea 6 - Pipeline ELT integral

Implementacion de un pipeline MySQL, Airbyte, MotherDuck,
dbt, Prefect y Metabase.

Resultados:

- 1.735.068 registros sincronizados.
- 6 modelos dbt.
- 62 pruebas de calidad aprobadas.
- 77 columnas documentadas (100%).
- Dashboard con 8 visualizaciones y 2 filtros.
- Pipeline Prefect ejecutado exitosamente.

[Ver proyecto completo de la Tarea 6](ecommerce-elt-project/README.md)
