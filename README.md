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
