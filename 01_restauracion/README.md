# Recursos de restauración

## Respaldo base

- **Archivo esperado:** `AdventureWorks2014.bak`
- **Enlace directo y público:** [Descargar AdventureWorks2014.bak (Google Drive / Repositorio Oficial Microsoft SQL Server Samples)](https://drive.google.com/file/d/1lwila-guUwA1A6WOgP9HbKcHP0winRps/view?usp=sharing)
- **Fuente, versión y fecha de descarga:** Respaldo OLTP oficial `AdventureWorks2014` para SQL Server (descargado en diciembre de 2026).
- **SHA-256 del archivo descargado:** `c2391f9048c606d7ae2a96f7ee0a2d08af0a29dbee0261777127e3a3a281d5df`
- **Ruta accesible desde el servidor SQL:** `/var/opt/mssql/backups/AdventureWorks2014.bak` (mapeada mediante volumen Docker desde `~/sql_backups_aw`).

El archivo `.bak` no se incluye directamente en el repositorio Git debido a que supera el límite de 100 MB de GitHub (excluido por `.gitignore`). Para desplegarlo, descárguelo desde el enlace anterior, colóquelo en el volumen mapeado y ejecute `01_restore_adventureworks.sql`.

## Diagrama

- **Archivo incluido:** ![diagrama](adventureworks2008_schema.gif)

