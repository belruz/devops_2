
# MS Vehículos - CI/CD con GitHub Actions y AWS ECS

Proyecto desarrollado para la asignatura **Ingeniería DevOps (DOY0101)**.

Microservicio REST desarrollado con **Spring Boot 4, Java 21 y Maven**, conectado a una base de datos MySQL. El proyecto utiliza Docker para empaquetar la aplicación, Docker Compose para la ejecución local y GitHub Actions para automatizar la integración continua, las pruebas, el análisis de calidad, los controles de seguridad y el despliegue en AWS.

La implementación final utiliza **Amazon ECS con AWS Fargate, Application Load Balancer, Amazon RDS, AWS Secrets Manager y Amazon CloudWatch**.

El proyecto conserva el workflow de despliegue en AWS EC2 desarrollado durante la evaluación anterior.

## 1. Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| Java 21 | Lenguaje de programación |
| Spring Boot 4 | Desarrollo del microservicio REST |
| Spring Data JPA | Acceso y persistencia de datos |
| Hibernate | Mapeo objeto-relacional |
| Maven | Gestión de dependencias y compilación |
| MySQL 8 | Motor de base de datos |
| JUnit y Mockito | Pruebas unitarias |
| JaCoCo | Cobertura de código |
| Spring Boot Actuator | Comprobación de salud |
| Swagger / OpenAPI | Documentación de la API |
| Git y GitHub | Control de versiones |
| GitHub Actions | Automatización CI/CD |
| SonarQube Cloud | Análisis de calidad y seguridad |
| Trivy | Escaneo de dependencias, secretos e imágenes Docker |
| Gitleaks | Revisión del historial de Git |
| Docker | Construcción y ejecución de contenedores |
| Docker Compose | Ejecución local y entorno de pruebas |
| Docker Hub | Registro de imágenes Docker |
| Amazon ECS | Orquestación de contenedores |
| AWS Fargate | Ejecución de contenedores administrados |
| Application Load Balancer | Distribución de solicitudes y comprobaciones de salud |
| Amazon RDS | Base de datos MySQL administrada |
| AWS Secrets Manager | Almacenamiento de credenciales de producción |
| Amazon CloudWatch | Monitorización, registros, métricas y alarmas |
| AWS EC2 | Infraestructura utilizada en la evaluación anterior |

## 2. Arquitectura general

La arquitectura final separa la ejecución del microservicio de la administración de la base de datos.

El microservicio se ejecuta como una tarea de Amazon ECS utilizando Fargate. Las solicitudes ingresan mediante un Application Load Balancer y los datos se almacenan en una instancia privada de Amazon RDS.

```mermaid
flowchart TD
    A[Desarrollador] --> B[GitHub - Rama main]
    B --> C[GitHub Actions]
    C --> D[Pruebas unitarias y JaCoCo]
    D --> E[SonarQube Cloud]
    D --> F[Trivy - Dependencias y secretos]
    E --> G[Construccion Docker]
    F --> G
    G --> H[Escaneo de imagen Docker]
    H --> I[Pruebas de aceptacion]
    I --> J[Docker Hub]
    J --> K[Aprobacion manual - production]
    K --> L[Amazon ECS - Fargate]
    U[Usuario autorizado] --> M[Application Load Balancer]
    M --> L
    L --> N[Amazon RDS - MySQL]
    S[AWS Secrets Manager] --> L
    L --> O[Amazon CloudWatch]
    M --> O
    N --> O
```

### 2.1. Arquitectura de ejecución en AWS

```text
Usuario autorizado
        |
        | HTTP :80
        v
Application Load Balancer
        |
        | HTTP :9004
        v
Amazon ECS - AWS Fargate
        |
        | JDBC / TLS :3306
        v
Amazon RDS - MySQL
```

Componentes adicionales:

- Docker Hub almacena las imágenes versionadas del microservicio.
- AWS Secrets Manager almacena la contraseña de conexión a RDS.
- Amazon CloudWatch centraliza registros, métricas y alarmas.
- GitHub Environments controla la aprobación del despliegue en producción.

## 3. Estructura del repositorio

```text
devops_2/
├── .github/
│   └── workflows/
│       ├── deploy.yml
│       └── deploy-ec2.yml
├── aws/
│   ├── task-definition.json
│   ├── cloudwatch-dashboard.json
│   └── cloudwatch-alarms.json
├── ms-vehiculos/
│   ├── .mvn/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/
│   │   │   │   └── cl/matiivilla/vehiculos/
│   │   │   │       ├── controller/
│   │   │   │       ├── dto/
│   │   │   │       ├── model/
│   │   │   │       ├── repository/
│   │   │   │       ├── service/
│   │   │   │       └── BibliotecaVehiculosApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml
│   │   └── test/
│   ├── .dockerignore
│   ├── .gitignore
│   ├── Dockerfile
│   ├── mvnw
│   ├── mvnw.cmd
│   └── pom.xml
├── scripts/
│   └── acceptance-tests.sh
├── .env.example
├── .gitignore
├── compose.yaml
└── README.md
```

### Archivos principales

| Archivo | Descripción |
|---|---|
| `.github/workflows/deploy.yml` | Pipeline principal de CI/CD con despliegue en Amazon ECS |
| `.github/workflows/deploy-ec2.yml` | Workflow histórico de despliegue en AWS EC2 |
| `aws/task-definition.json` | Definición base de la tarea ECS |
| `aws/cloudwatch-dashboard.json` | Configuración del dashboard de CloudWatch |
| `aws/cloudwatch-alarms.json` | Configuración exportada de las alarmas |
| `scripts/acceptance-tests.sh` | Pruebas automatizadas de aceptación |
| `ms-vehiculos/Dockerfile` | Construcción de la imagen del microservicio |
| `compose.yaml` | Configuración de los contenedores locales |
| `.env.example` | Plantilla de variables de entorno |
| `.gitignore` | Exclusión de archivos locales, temporales y sensibles |
| `application.yml` | Configuración de Spring Boot |

## 4. Estrategia de control de versiones

El proyecto utiliza Git y GitHub como sistema de control de versiones.

Se trabaja exclusivamente sobre la rama `main`, siguiendo las instrucciones establecidas para la evaluación.

Los commits utilizan mensajes descriptivos que permiten identificar el propósito de cada modificación y mantener la trazabilidad del desarrollo.

Ejemplos de tipos de commits:

| Prefijo | Propósito |
|---|---|
| `feat:` | Incorporación de funcionalidades |
| `fix:` | Corrección de errores |
| `ci:` | Cambios relacionados con CI/CD |
| `test:` | Incorporación o configuración de pruebas |
| `docs:` | Actualización de documentación |
| `chore:` | Configuración y mantenimiento |

Cada imagen Docker publicada se identifica mediante el SHA del commit correspondiente.

El entorno `production` permite desplegar únicamente desde la rama `main`.

## 5. Prerrequisitos

### Ejecución local

- Git.
- Docker Engine o Docker Desktop.
- Docker Compose v2.
- Puerto 9004 disponible.

### Compilación y ejecución de pruebas

- JDK 21.
- Maven o Maven Wrapper incluido en el proyecto.

### Ejecución del pipeline

- Repositorio GitHub con GitHub Actions habilitado.
- Proyecto configurado en SonarQube Cloud.
- Repositorio y token de acceso en Docker Hub.
- Secretos configurados en GitHub.
- Entorno `production` con aprobación manual.

### Despliegue en AWS

- Cuenta AWS Academy con sesión activa.
- Credenciales temporales vigentes.
- Clúster Amazon ECS.
- Servicio ECS configurado con Fargate.
- Application Load Balancer y Target Group.
- Instancia Amazon RDS.
- AWS Secrets Manager.
- Rol de ejecución con los permisos correspondientes.
- Grupo de registros de Amazon CloudWatch.

## 6. Variables de entorno y secretos

El proyecto utiliza variables de entorno y servicios de almacenamiento de secretos para evitar incorporar contraseñas directamente en el código fuente.

### 6.1. Variables de ejecución del microservicio

| Variable | Uso |
|---|---|
| `DB_URL` | URL JDBC de conexión a MySQL |
| `DB_USERNAME` | Usuario de conexión a la base de datos |
| `DB_PASSWORD` | Contraseña del usuario de aplicación |
| `SERVER_PORT` | Puerto HTTP del microservicio |
| `MYSQL_ROOT_PASSWORD` | Contraseña del administrador MySQL utilizada en Docker Compose |
| `VEHICULOS_IMAGE` | Imagen Docker utilizada por Docker Compose |

### 6.2. Repository secrets de GitHub

| Secreto | Uso |
|---|---|
| `SONAR_TOKEN` | Autenticación del análisis en SonarQube Cloud |
| `DOCKERHUB_USERNAME` | Usuario del registro Docker Hub |
| `DOCKERHUB_TOKEN` | Token de acceso para publicar imágenes Docker |

La configuración actual de SonarQube utiliza la organización `belruz` y el identificador de proyecto `belruz_devops_2`.

### 6.3. Environment secrets de producción

Los siguientes secretos se almacenan en el entorno `production` de GitHub:

| Secreto | Uso |
|---|---|
| `AWS_ACCESS_KEY_ID` | Identificador de acceso temporal de AWS |
| `AWS_SECRET_ACCESS_KEY` | Clave secreta temporal de AWS |
| `AWS_SESSION_TOKEN` | Token de sesión de AWS Academy |

Los secretos de AWS se encuentran separados de los secretos generales del repositorio.

El job de despliegue obtiene acceso a estas credenciales después de superar las reglas de protección y recibir la aprobación del entorno `production`.

### 6.4. Secretos del workflow histórico de EC2

| Secreto | Uso |
|---|---|
| `EC2_HOST` | Dirección de la instancia EC2 |
| `EC2_USER` | Usuario SSH de la instancia |
| `EC2_SSH_KEY` | Clave privada utilizada para la conexión SSH |
| `MYSQL_ROOT_PASSWORD` | Contraseña del administrador MySQL |
| `DB_PASSWORD` | Contraseña del usuario de aplicación |

Estos secretos corresponden al despliegue realizado durante la evaluación anterior.

### 6.5. AWS Secrets Manager

En producción, la contraseña de MySQL se almacena en:

```text
vehiculos/rds/password
```

La definición de tarea ECS referencia el secreto mediante su ARN, sin almacenar directamente la contraseña.

Durante el inicio del contenedor, ECS obtiene el valor del secreto utilizando el rol de ejecución y lo incorpora como la variable de entorno `DB_PASSWORD`.

## 7. Instalación y ejecución local

Clonar el repositorio:

```bash
git clone https://github.com/belruz/devops_2.git
cd devops_2
```

Crear un archivo `.env` a partir de `.env.example`.

En Windows:

```powershell
Copy-Item .env.example .env
```

En Linux o macOS:

```bash
cp .env.example .env
```

Configurar contraseñas de desarrollo:

```dotenv
MYSQL_ROOT_PASSWORD=CAMBIAR_CLAVE_ROOT
DB_PASSWORD=CAMBIAR_CLAVE_APLICACION
```

No utilizar credenciales de producción en el entorno local.

Construir e iniciar los servicios:

```bash
docker compose up -d --build
```

Comprobar el estado:

```bash
docker compose ps
```

Consultar los registros:

```bash
docker compose logs -f ms-vehiculos
```

Verificar la salud del microservicio:

```bash
curl http://localhost:9004/actuator/health
```

Detener los contenedores sin eliminar los datos persistentes:

```bash
docker compose down
```

El archivo `.env` se encuentra excluido del control de versiones.

## 8. Docker y Docker Compose

### 8.1. Dockerfile

El microservicio utiliza un Dockerfile de múltiples etapas (multi-stage build).

La primera etapa utiliza Maven con Java 21 para compilar el proyecto y ejecutar las pruebas durante la construcción de la imagen.

La segunda etapa utiliza una imagen Java 21 JRE para ejecutar el archivo JAR generado.

Características:

- Separación entre compilación y ejecución.
- Imagen final sin herramientas de compilación innecesarias.
- Ejecución mediante un usuario sin privilegios de administrador.
- Puerto 9004 expuesto.
- Ejecución del JAR de Spring Boot.
- Construcción reproducible mediante Docker.

### 8.2. Docker Compose

El archivo `compose.yaml` define dos servicios:

| Servicio | Función |
|---|---|
| `mysql` | Base de datos MySQL 8.0 |
| `ms-vehiculos` | Microservicio REST de vehículos |

La base de datos dispone de:

- Volumen persistente `mysql_data`.
- Comprobación de salud.
- Red interna de Docker Compose.
- Usuario de aplicación independiente del usuario administrador.

El microservicio espera a que MySQL se encuentre saludable antes de iniciarse.

Por defecto, Docker Compose utiliza la imagen `ms-vehiculos:1.0` cuando no se define la variable `VEHICULOS_IMAGE`.

Durante las pruebas de aceptación, GitHub Actions utiliza la imagen construida para el commit que está siendo evaluado.

## 9. Base de datos

### 9.1. Entorno local

| Parámetro | Valor |
|---|---|
| Motor | MySQL 8.0 |
| Base de datos | `vehiculos` |
| Usuario | `vehiculos_user` |
| Servicio Docker Compose | `mysql` |
| Puerto interno | 3306 |
| Volumen persistente | `mysql_data` |
| URL JDBC | `jdbc:mysql://mysql:3306/vehiculos` |

MySQL no publica el puerto 3306 hacia Internet.

Para ingresar a MySQL desde Docker Compose:

```bash
docker compose exec mysql mysql -u vehiculos_user -p vehiculos
```

Consultas de ejemplo:

```sql
SHOW TABLES;

SELECT * FROM vehiculos;
```

### 9.2. Entorno de producción

La implementación final utiliza Amazon RDS en lugar de ejecutar MySQL como un contenedor dentro de ECS.

| Parámetro | Valor |
|---|---|
| Servicio | Amazon RDS |
| Identificador | `vehiculos-db` |
| Motor | MySQL 8.4 |
| Clase de instancia | db.t4g.micro |
| Almacenamiento | 20 GiB |
| Disponibilidad | Single-AZ |
| Base de datos | `vehiculos` |
| Usuario de aplicación | `vehiculos_user` |
| Puerto | 3306 |
| Acceso público | Deshabilitado |
| Cifrado de almacenamiento | Habilitado |
| Conexión cifrada mediante TLS | Habilitada |

El usuario de aplicación dispone de permisos limitados sobre la base de datos `vehiculos`, incluyendo operaciones CRUD y los permisos de esquema necesarios para Hibernate.

La conexión JDBC utiliza `sslMode=REQUIRED`.

La contraseña se obtiene desde AWS Secrets Manager.

El Security Group de RDS permite conexiones únicamente desde el Security Group asociado al servicio ECS.

## 10. API REST

El microservicio permite realizar operaciones CRUD sobre vehículos.

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/` | Información básica de la API |
| GET | `/api/v1/vehiculos` | Listar todos los vehículos |
| GET | `/api/v1/vehiculos/{id}` | Buscar un vehículo por identificador |
| POST | `/api/v1/vehiculos` | Registrar un vehículo |
| PUT | `/api/v1/vehiculos/{id}` | Actualizar un vehículo |
| DELETE | `/api/v1/vehiculos/{id}` | Eliminar un vehículo |
| GET | `/actuator/health` | Consultar el estado de salud |
| GET | `/v3/api-docs` | Obtener documentación OpenAPI |
| GET | `/swagger-ui/index.html` | Interfaz Swagger UI |

### Acceso local

Swagger UI:

```text
http://localhost:9004/swagger-ui/index.html
```

Documentación OpenAPI:

```text
http://localhost:9004/v3/api-docs
```

Comprobación de salud:

```text
http://localhost:9004/actuator/health
```

### Acceso en AWS

El acceso se realiza mediante el nombre DNS del Application Load Balancer.

```text
http://DNS_DEL_ALB/swagger-ui/index.html
```

```text
http://DNS_DEL_ALB/api/v1/vehiculos
```

```text
http://DNS_DEL_ALB/actuator/health
```

Se debe reemplazar `DNS_DEL_ALB` por la dirección vigente del balanceador.

El acceso externo está restringido mediante Security Groups a la dirección IP autorizada.

## 11. Pruebas unitarias y cobertura

El proyecto conserva las 10 pruebas unitarias originales de `VehiculoServiceTest`, proporcionadas para la evaluación.

Las pruebas utilizan JUnit y Mockito para verificar el comportamiento de la capa de servicio.

Se comprueban operaciones y condiciones relacionadas con:

- Listado de vehículos.
- Búsqueda por identificador.
- Creación de vehículos.
- Actualización de vehículos.
- Eliminación de vehículos.
- Identificadores inexistentes.
- Conflictos por registros duplicados.

No se modificaron las pruebas unitarias originales.

### Ejecución en Windows

```powershell
cd ms-vehiculos
.\mvnw.cmd clean verify
```

### Ejecución en Linux o macOS

```bash
cd ms-vehiculos
chmod +x mvnw
./mvnw clean verify
```

### Reportes generados

```text
ms-vehiculos/target/surefire-reports/
ms-vehiculos/target/site/jacoco/
```

JaCoCo genera reportes de cobertura que posteriormente son utilizados durante el análisis de SonarQube Cloud.

## 12. Análisis de calidad con SonarQube Cloud

SonarQube Cloud analiza el código fuente para identificar problemas relacionados con:

- Seguridad.
- Fiabilidad.
- Mantenibilidad.
- Cobertura de código.
- Duplicación.
- Calidad general del proyecto.

El pipeline utiliza la siguiente configuración:

| Parámetro | Valor |
|---|---|
| Organización | `belruz` |
| Project Key | `belruz_devops_2` |
| Rama | `main` |
| Servidor | `https://sonarcloud.io` |
| Reporte de cobertura | JaCoCo XML |

Proyecto:

https://sonarcloud.io/dashboard?id=belruz_devops_2&branch=main

El análisis utiliza:

```text
sonar.qualitygate.wait=true
```

Esto obliga al pipeline a esperar el resultado del Quality Gate antes de continuar.

Si el Quality Gate falla, la construcción y publicación de la imagen Docker y el despliegue en producción quedan bloqueados.


### Resultados del análisis de calidad

Los resultados del último análisis disponible en SonarQube Cloud fueron verificados durante la preparación de la Evaluación Final Transversal.

| Indicador | Resultado |
|---|---|
| Quality Gate | Passed |
| Líneas de código | 331 |
| Cobertura de código | 82,3 % |
| Duplicación | 0,0 % |
| Problemas abiertos o confirmados | 0 |
| Security Issues | 0 |
| Security Hotspots | 0 |
| Reliability Issues | 0 |
| Maintainability Issues | 0 |
| Security Rating | A |
| Security Review Rating | A |
| Reliability Rating | A |
| Maintainability Rating | A |

El análisis cumple todas las condiciones del Quality Gate configurado.

La cobertura se mantiene en un 82,3 %, conservando las 10 pruebas unitarias originales del proyecto.

Los resultados corresponden a los problemas identificados por SonarQube Cloud y se complementan con los análisis de dependencias, secretos e imágenes Docker realizados mediante Trivy.

En la ejecución número 16 del pipeline de CI/CD con Amazon ECS, el job de SonarQube finalizó correctamente, permitiendo continuar con las siguientes etapas del despliegue.


## 13. Seguridad con Trivy y Gitleaks

### 13.1. Escaneo de dependencias

Trivy analiza las dependencias Maven del microservicio para identificar vulnerabilidades conocidas.

Se consideran las severidades:

- UNKNOWN.
- LOW.
- MEDIUM.
- HIGH.
- CRITICAL.

El pipeline verifica que se haya realizado el análisis Maven y bloquea la construcción y el despliegue cuando existen vulnerabilidades de severidad CRITICAL.

### 13.2. Escaneo de secretos

Trivy revisa los archivos del repositorio para detectar posibles credenciales expuestas.

El reporte generado conserva información sobre:

- Archivo afectado.
- Regla de detección.
- Severidad.
- Línea del posible secreto.

Los valores de los secretos detectados no se incluyen en el reporte publicado.

Si se detecta algún posible secreto, el job falla y el pipeline no continúa hacia el despliegue.

### 13.3. Escaneo de la imagen Docker

Una vez construida la imagen, Trivy analiza sus paquetes y dependencias.

Si se detectan vulnerabilidades críticas, la imagen no se publica ni se despliega.

La política implementada bloquea vulnerabilidades CRITICAL; las vulnerabilidades de otras severidades quedan registradas para su revisión.

### 13.4. Revisión del historial de Git

Debido al cambio de visibilidad del repositorio de privado a público, se realizó una revisión adicional del historial de Git utilizando Gitleaks.

La herramienta se ejecutó mediante Docker, sin modificar los archivos del proyecto.

```powershell
docker run --rm -v "${PWD}:/repo:ro" ghcr.io/gitleaks/gitleaks:latest git --log-opts="--all" --redact=100 /repo
```

Esta revisión complementa el escaneo de secretos realizado por Trivy.

Gitleaks se utilizó como una comprobación manual adicional y no forma parte del pipeline automatizado.

## 14. Pruebas de aceptación

Se incorporó el archivo:

```text
scripts/acceptance-tests.sh
```

Este script realiza pruebas HTTP sobre la imagen Docker construida durante la ejecución del pipeline.

GitHub Actions inicia un entorno temporal con Docker Compose, utilizando una instancia MySQL y el microservicio que será publicado.

Las credenciales de MySQL utilizadas durante estas pruebas se generan aleatoriamente.

### Casos de aceptación

| N.º | Prueba | Resultado esperado |
|---|---|---|
| 1 | Comprobar `/actuator/health` | HTTP 200 y estado UP |
| 2 | Consultar documentación OpenAPI | HTTP 200 y JSON válido |
| 3 | Listar vehículos | HTTP 200 y arreglo JSON |
| 4 | Buscar un vehículo inexistente | HTTP 404 |
| 5 | Crear un vehículo de prueba | HTTP 201 |
| 6 | Consultar el vehículo creado | HTTP 200 |
| 7 | Intentar crear un vehículo duplicado | HTTP 409 |
| 8 | Eliminar el vehículo de prueba | HTTP 204 |
| 9 | Consultar el vehículo eliminado | HTTP 404 |

El script utiliza Bash, curl y jq para ejecutar las solicitudes y verificar las respuestas.

Las pruebas deben finalizar correctamente antes de publicar la imagen en Docker Hub.

Al finalizar, se guardan los registros del entorno de prueba y se eliminan los contenedores y volúmenes temporales.

Estas pruebas no utilizan la base de datos RDS de producción.

## 15. Registro de imágenes Docker

La implementación final utiliza Docker Hub como registro de imágenes.

Repositorio:

https://hub.docker.com/r/belruz/ms-vehiculos

Las imágenes se publican con dos etiquetas:

```text
belruz/ms-vehiculos:<SHA_DEL_COMMIT>
belruz/ms-vehiculos:latest
```

La etiqueta SHA permite relacionar una imagen con el commit utilizado durante su construcción.

La etiqueta `latest` facilita la identificación de la última imagen publicada.

El despliegue en ECS utiliza la etiqueta SHA y no la etiqueta `latest`.

La imagen se publica únicamente después de superar:

1. Pruebas unitarias.
2. Quality Gate.
3. Escaneo de dependencias.
4. Escaneo de secretos.
5. Escaneo de imagen Docker.
6. Pruebas de aceptación.

Para descargar una imagen:

```bash
docker pull belruz/ms-vehiculos:latest
```

Para descargar una versión específica:

```bash
docker pull belruz/ms-vehiculos:b9e385a60cde9d7e644e83ba70d219793a8274ea
```

## 16. Pipeline CI/CD con GitHub Actions

El workflow principal se encuentra en:

```text
.github/workflows/deploy.yml
```

Nombre del workflow:

```text
CI/CD Vehiculos - Amazon ECS
```

Se ejecuta automáticamente cuando se realiza un push a `main`.

También permite ejecución manual mediante `workflow_dispatch`.

### 16.1. Flujo del pipeline

```mermaid
flowchart TD
    A[Push a main o ejecucion manual] --> B[Job 1 - Pruebas]
    B --> C[Job 2 - SonarQube]
    B --> D[Job 3 - Seguridad]
    B --> E[Job 4 - Docker]
    C --> E
    D --> E
    E --> F[Construccion y escaneo Docker]
    F --> G[Pruebas de aceptacion]
    G --> H[Publicacion Docker Hub]
    H --> I[Aprobacion manual production]
    I --> J[Job 5 - Despliegue ECS]
    J --> K[Verificacion de revision e imagen]
    K --> L[Despliegue finalizado]
```

### 16.2. Job 1: Compilación y pruebas unitarias

Identificador:

```text
pruebas
```

Funciones:

- Descargar el código fuente.
- Configurar Java 21.
- Ejecutar `mvn -B clean verify`.
- Ejecutar las 10 pruebas unitarias originales.
- Generar reportes de JaCoCo.
- Publicar los resultados como artefactos.

### 16.3. Job 2: Calidad y seguridad SonarQube

Identificador:

```text
sonar
```

Depende del job `pruebas`.

Funciones:

- Descargar el código y su historial.
- Configurar Java 21.
- Verificar la existencia del token de SonarQube.
- Ejecutar el análisis de calidad y seguridad.
- Importar el reporte de JaCoCo.
- Esperar el resultado del Quality Gate.

Si el Quality Gate falla, el pipeline no continúa hacia Docker.

### 16.4. Job 3: Seguridad de dependencias y secretos

Identificador:

```text
seguridad
```

Depende del job `pruebas`.

Funciones:

- Instalar Trivy.
- Escanear dependencias Maven.
- Identificar vulnerabilidades conocidas.
- Bloquear vulnerabilidades críticas.
- Escanear posibles secretos.
- Generar reportes de seguridad sin exponer los valores detectados.

Este job puede ejecutarse en paralelo con el análisis de SonarQube.

### 16.5. Job 4: Construcción y seguridad de imagen Docker

Identificador:

```text
docker
```

Depende de los jobs:

```text
pruebas
sonar
seguridad
```

Funciones:

- Construir la imagen Docker del microservicio.
- Identificar la imagen mediante el SHA del commit.
- Analizar vulnerabilidades de la imagen con Trivy.
- Bloquear vulnerabilidades críticas.
- Iniciar un entorno temporal mediante Docker Compose.
- Ejecutar las pruebas de aceptación.
- Guardar reportes y registros.
- Eliminar los recursos temporales.
- Autenticarse en Docker Hub.
- Publicar la imagen versionada.
- Publicar la etiqueta `latest`.

La publicación de imágenes se realiza exclusivamente desde `main`.

### 16.6. Job 5: Despliegue en Amazon ECS

Identificador:

```text
desplegar_ecs
```

Depende del job `docker`.

El job está asociado al entorno protegido `production`.

Funciones:

- Esperar la aprobación manual del despliegue.
- Descargar el código del repositorio.
- Configurar las credenciales temporales de AWS.
- Verificar que las credenciales correspondan a la cuenta configurada.
- Comprobar que el servicio ECS esté activo.
- Actualizar la imagen de `aws/task-definition.json`.
- Registrar una nueva revisión de la definición de tarea.
- Actualizar el servicio ECS existente.
- Esperar que el servicio alcance un estado estable.
- Verificar la revisión desplegada.
- Verificar la imagen Docker utilizada.
- Comprobar que exista una tarea en ejecución.
- Generar un resumen del despliegue.

El pipeline utiliza las acciones oficiales:

```text
aws-actions/configure-aws-credentials
aws-actions/amazon-ecs-render-task-definition
aws-actions/amazon-ecs-deploy-task-definition
```

El job tiene configurado un tiempo de espera de estabilidad de 20 minutos y un tiempo máximo de ejecución de 30 minutos.

También utiliza un grupo de concurrencia para evitar despliegues simultáneos del mismo servicio.

## 17. Aprobación manual del despliegue

Se configuró un entorno de GitHub denominado:

```text
production
```

El entorno dispone de las siguientes reglas:

| Configuración | Valor |
|---|---|
| Required reviewers | Habilitado |
| Revisor autorizado | `belruz` |
| Prevent self-review | Deshabilitado |
| Wait timer | Deshabilitado |
| Bypass de administradores | Deshabilitado |
| Ramas autorizadas | Exclusivamente `main` |
| Credenciales AWS | Environment secrets |

Después de superar las pruebas y publicar la imagen, GitHub Actions detiene el job de despliegue y solicita una revisión.

El revisor debe seleccionar:

```text
Review deployments
Approve and deploy
```

Una vez aprobado, el pipeline continúa automáticamente con el despliegue en AWS.

Esta configuración permite demostrar un mecanismo de autorización previo al despliegue.

Para el entorno académico se permite la autorrevisión. En un entorno productivo real sería recomendable utilizar un revisor independiente y habilitar la prevención de autorrevisión.

## 18. Infraestructura en Amazon ECS

### 18.1. Clúster y servicio

| Parámetro | Configuración |
|---|---|
| Región | us-east-1 |
| Clúster | `doy0101-vehiculos` |
| Servicio | `ms-vehiculos-service` |
| Capacidad | FARGATE |
| Tareas deseadas | 1 |
| Arquitectura | X86_64 |
| Sistema operativo | Linux |
| Estrategia | Rolling Update |
| Container Insights | Enhanced |
| Auto Scaling | No configurado |

### 18.2. Definición de tarea

| Parámetro | Configuración |
|---|---|
| Familia | `ms-vehiculos` |
| CPU | 512 unidades (0,5 vCPU) |
| Memoria | 1024 MiB |
| Modo de red | awsvpc |
| Puerto del contenedor | 9004 |
| Registro de imágenes | Docker Hub |
| Rol de ejecución | LabRole |
| Controlador de registros | awslogs |
| Grupo de registros | `/ecs/ms-vehiculos` |

La definición base se encuentra en:

```text
aws/task-definition.json
```

El pipeline modifica la imagen Docker durante cada despliegue, utilizando el SHA del commit.

### 18.3. Estrategia de despliegue

El servicio utiliza una estrategia Rolling Update:

| Parámetro | Valor |
|---|---|
| Minimum healthy percent | 100 % |
| Maximum percent | 200 % |
| Desired count | 1 |
| Circuit Breaker | Habilitado |
| Rollback automático | Habilitado |

Durante una actualización pueden existir temporalmente dos tareas: la versión anterior y la nueva.

Cuando la nueva tarea supera las comprobaciones de salud, ECS retira la versión anterior.

Este comportamiento corresponde a una actualización progresiva y no a Auto Scaling.

## 19. Application Load Balancer

Se utiliza un Application Load Balancer para recibir solicitudes y dirigirlas hacia la tarea saludable del microservicio.

| Parámetro | Valor |
|---|---|
| Nombre | `alb-vehiculos` |
| Tipo | Application Load Balancer |
| Esquema | Internet-facing |
| Listener | HTTP 80 |
| Target Group | `tg-vehiculos` |
| Tipo de destino | IP |
| Puerto de destino | 9004 |
| Zonas de disponibilidad | Dos |

### 19.1. Comprobaciones de salud

El Target Group utiliza el endpoint de Spring Boot Actuator:

```text
/actuator/health
```

Configuración definitiva:

| Parámetro | Valor |
|---|---|
| Protocolo | HTTP |
| Puerto | Puerto de tráfico |
| Ruta | `/actuator/health` |
| Intervalo | 15 segundos |
| Tiempo de espera | 5 segundos |
| Umbral saludable | 2 |
| Umbral no saludable | 2 |
| Código HTTP esperado | 200 |
| Período de gracia ECS | 180 segundos |

El balanceador dirige las solicitudes hacia los destinos considerados saludables.

## 20. Seguridad de red en AWS

Se utilizaron tres Security Groups para controlar la comunicación entre los componentes.

| Security Group | Puerto de entrada | Origen autorizado |
|---|---|---|
| `alb-vehiculos-sg` | TCP 80 | Dirección IP pública autorizada |
| `ecs-vehiculos-sg` | TCP 9004 | Security Group del ALB |
| `rds-vehiculos-sg` | TCP 3306 | Security Group de ECS |

Flujo de comunicación:

```text
IP autorizada
     |
     v
ALB Security Group :80
     |
     v
ECS Security Group :9004
     |
     v
RDS Security Group :3306
```

La instancia RDS no dispone de acceso público.

El puerto 9004 del microservicio no se encuentra habilitado directamente para conexiones desde Internet.

Las tareas Fargate utilizan una dirección IP pública para acceder a los servicios externos necesarios, incluyendo Docker Hub, mientras las conexiones entrantes se restringen mediante Security Groups.

## 21. Recuperación ante fallos y rollback

Durante la primera ejecución del despliegue automatizado, ECS registró la revisión `ms-vehiculos:2`.

La nueva revisión inició correctamente, pero presentó fallos en las comprobaciones de salud del Application Load Balancer.

El mecanismo Deployment Circuit Breaker detectó el problema y restauró automáticamente la revisión anterior `ms-vehiculos:1`.

### Diagnóstico realizado

- Revisión de eventos del servicio ECS.
- Revisión de registros en Amazon CloudWatch.
- Verificación del inicio de Spring Boot.
- Verificación del puerto 9004.
- Comparación de las definiciones de tarea.
- Revisión de destinos saludables y no saludables.
- Comprobación del endpoint `/actuator/health`.

### Ajustes realizados

| Parámetro | Configuración anterior | Configuración definitiva |
|---|---:|---:|
| Intervalo de Health Check | 30 segundos | 15 segundos |
| Umbral saludable | 5 | 2 |
| Período de gracia ECS | 120 segundos | 180 segundos |

Se realizó un segundo intento del job de despliegue sin modificar el código fuente ni construir una imagen diferente.

El segundo intento registró la revisión `ms-vehiculos:3` y finalizó correctamente.

### Resultados

| Indicador | Primer intento | Segundo intento |
|---|---|---|
| Revisión | ms-vehiculos:2 | ms-vehiculos:3 |
| Despliegue | Fallido | Exitoso |
| Health Check | Fallido | Saludable |
| Rollback | Ejecutado | No necesario |
| Tareas fallidas en el despliegue exitoso | No aplica | 0 |
| Tiempo del despliegue exitoso en ECS | No aplica | 2 minutos y 6 segundos |

Los resultados indican que los ajustes de salud y tiempo de gracia permitieron completar el despliegue. No se aisló individualmente cuál de los ajustes fue determinante.

Esta situación permitió comprobar el funcionamiento del rollback automático y la importancia de la monitorización durante los despliegues.

## 22. Monitorización con Amazon CloudWatch

Se implementó Amazon CloudWatch para centralizar los registros y observar el comportamiento del microservicio, el balanceador y la base de datos.

### 22.1. Registros

Grupo de registros:

```text
/ecs/ms-vehiculos
```

Configuración:

| Parámetro | Valor |
|---|---|
| Controlador | awslogs |
| Región | us-east-1 |
| Prefijo de flujo | ecs |
| Retención | 7 días |

Los registros permiten consultar:

- Inicio y cierre de Spring Boot.
- Inicio del servidor Tomcat.
- Conexiones a la base de datos.
- Operaciones de Hibernate.
- Errores de ejecución.
- Diagnóstico de fallos de despliegue.

### 22.2. Container Insights

El clúster ECS dispone de Container Insights con observabilidad mejorada.

```text
containerInsights = enhanced
```

Las métricas utilizadas incluyen:

| Métrica | Estadística | Período |
|---|---|---|
| TaskCpuUtilization | Average | 1 minuto |
| TaskMemoryUtilization | Average | 1 minuto |
| DesiredTaskCount | Average | 1 minuto |
| RunningTaskCount | Average | 1 minuto |
| PendingTaskCount | Average | 1 minuto |

### 22.3. Métricas del Application Load Balancer

| Métrica | Estadística | Período |
|---|---|---|
| RequestCount | Sum | 1 minuto |
| HTTPCode_Target_2XX_Count | Sum | 1 minuto |
| HTTPCode_Target_4XX_Count | Sum | 1 minuto |
| HTTPCode_Target_5XX_Count | Sum | 1 minuto |
| TargetResponseTime | Average | 1 minuto |
| TargetResponseTime | p99 | 1 minuto |
| HealthyHostCount | Minimum | 1 minuto |
| UnHealthyHostCount | Maximum | 1 minuto |

Estas métricas permiten observar solicitudes, tiempos de respuesta, códigos HTTP y disponibilidad.

La ausencia de datos en una métrica de errores no demuestra por sí sola la ausencia total de errores.

### 22.4. Métricas de Amazon RDS

| Métrica | Estadística | Período |
|---|---|---|
| CPUUtilization | Average | 1 minuto |
| DatabaseConnections | Average | 1 minuto |
| FreeableMemory | Minimum | 1 minuto |
| FreeStorageSpace | Minimum | 1 minuto |

Estas métricas permiten monitorizar los recursos de la base de datos y las conexiones realizadas por el microservicio.

## 23. Dashboard de CloudWatch

Se creó un dashboard personalizado denominado:

```text
doy0101-vehiculos-Ruz
```

El dashboard centraliza las métricas de ECS, Application Load Balancer y Amazon RDS.

Contiene ocho gráficos y un widget de alarmas.

| N.º | Componente |
|---|---|
| 1 | ECS - Utilización de CPU y memoria |
| 2 | ECS - Estado y cantidad de tareas |
| 3 | ALB - Solicitudes y respuestas HTTP |
| 4 | ALB - Latencia promedio y p99 |
| 5 | ALB - Disponibilidad de destinos |
| 6 | RDS - Utilización de CPU |
| 7 | RDS - Conexiones a MySQL |
| 8 | RDS - Memoria y almacenamiento disponibles |
| 9 | Estado de alarmas del microservicio |

Configuración de visualización:

- Período de métricas: 1 minuto.
- Rango inicial: última hora.
- Actualización automática: 1 minuto en la consola.
- Región de las métricas: us-east-1.

La configuración fue exportada al archivo:

```text
aws/cloudwatch-dashboard.json
```

Para crear o actualizar el dashboard desde AWS CLI, utilizando credenciales autorizadas:

```bash
aws cloudwatch put-dashboard \
  --dashboard-name doy0101-vehiculos-Ruz \
  --dashboard-body file://aws/cloudwatch-dashboard.json \
  --region us-east-1
```

El comando debe ejecutarse desde la raíz del repositorio.

Los identificadores de los recursos deben actualizarse si se utiliza una infraestructura AWS diferente.

## 24. Alarmas de CloudWatch

Se configuraron tres alarmas para detectar condiciones anormales.

| Alarma | Condición | Evaluación |
|---|---|---|
| vehiculos-ecs-cpu-alta | CPU superior al 80 % | 3 períodos consecutivos de 1 minuto |
| vehiculos-alb-sin-destinos-saludables | Menos de 1 destino saludable | 2 períodos consecutivos de 1 minuto |
| vehiculos-alb-errores-5xx | 5 o más respuestas HTTP 5XX del microservicio | 1 período de 5 minutos |

### Configuración de datos faltantes

| Alarma | TreatMissingData |
|---|---|
| CPU elevada | missing |
| Destinos saludables | breaching |
| Errores 5XX | notBreaching |

La alarma de disponibilidad utiliza la estadística Maximum de HealthyHostCount para detectar la ausencia total de destinos saludables según los datos recibidos.

La configuración de las alarmas se exportó al archivo:

```text
aws/cloudwatch-alarms.json
```

Las tres alarmas fueron verificadas posteriormente en estado OK.

Estados posibles:

- OK.
- ALARM.
- INSUFFICIENT_DATA.

Las alarmas se utilizan exclusivamente para monitorización.

No se configuraron notificaciones SNS ni acciones automáticas de escalamiento.

## 25. Pruebas de tráfico

Se realizaron pruebas de tráfico controlado desde PowerShell para observar el comportamiento del microservicio desplegado en AWS.

Se ejecutaron:

- 300 solicitudes GET al endpoint `/api/v1/vehiculos`.
- 40 solicitudes GET al endpoint inexistente `/no-existe`.

### Resultados

| Prueba | Solicitudes | Respuesta esperada | Resultado |
|---|---:|---|---:|
| Consultar vehículos | 300 | HTTP 200 | 300 |
| Consultar ruta inexistente | 40 | HTTP 404 | 40 |
| Total | 340 | Respuestas esperadas | 340 |

No se observaron respuestas inesperadas durante estas pruebas.

Las respuestas HTTP 404 fueron generadas intencionalmente para comprobar el registro de errores del cliente.

### Comandos utilizados

Configurar la dirección del balanceador:

```powershell
$baseUrl = "http://DNS_DEL_ALB"
```

Generar solicitudes exitosas:

```powershell
1..300 | ForEach-Object { (Invoke-WebRequest -Uri "$baseUrl/api/v1/vehiculos" -UseBasicParsing -TimeoutSec 10).StatusCode; Start-Sleep -Milliseconds 100 } | Group-Object
```

Generar solicitudes HTTP 404:

```powershell
1..40 | ForEach-Object { try { (Invoke-WebRequest -Uri "$baseUrl/no-existe" -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop).StatusCode } catch { if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { "Error de conexion" } }; Start-Sleep -Milliseconds 100 } | Group-Object
```

### Observaciones

Durante las pruebas se observaron:

- Incremento de RequestCount.
- Registro de respuestas HTTP 2XX.
- Registro de respuestas HTTP 4XX.
- Nuevas mediciones de latencia promedio y p99.
- Aumento temporal de utilización de CPU.
- Consumo de memoria relativamente estable.
- Un destino saludable y ningún destino no saludable durante el tráfico de prueba.

La prueba realizada corresponde a tráfico secuencial controlado. No constituye una prueba de estrés máxima ni una evaluación de capacidad concurrente.

## 26. Artefactos de GitHub Actions

El pipeline genera artefactos que permiten conservar evidencias de las diferentes etapas.

| Artefacto | Contenido |
|---|---|
| `reportes-pruebas` | Resultados de pruebas unitarias y cobertura JaCoCo |
| `reportes-seguridad` | Resultados del escaneo de dependencias y secretos |
| `reportes-imagen-docker` | Análisis de vulnerabilidades de la imagen |
| `reportes-aceptacion` | Resultados de pruebas HTTP y registros del entorno temporal |
| `reportes-despliegue-ecs` | Resumen de la revisión e imagen desplegadas en ECS |

Los artefactos permiten consultar los resultados de una ejecución del pipeline y conservar evidencias de los controles realizados.

El artefacto de despliegue contiene un resumen, evitando publicar las respuestas JSON completas de la infraestructura AWS.

## 27. Resultados finales de la implementación

La ejecución número 16 del workflow, correspondiente al segundo intento, finalizó correctamente con los cinco jobs aprobados.

| Indicador | Resultado |
|---|---|
| Pruebas unitarias | 10 aprobadas |
| Quality Gate | Passed |
| Escaneo de dependencias | Aprobado |
| Escaneo de secretos | Aprobado |
| Construcción Docker | Exitosa |
| Escaneo de imagen Docker | Aprobado |
| Pruebas de aceptación | 9 aprobadas |
| Publicación Docker Hub | Exitosa |
| Aprobación manual | Verificada |
| Despliegue automático ECS | Exitoso |
| Revisión desplegada | ms-vehiculos:3 |
| Tareas en ejecución | 1 |
| Rollback automático | Comprobado |
| Target Group | Healthy |
| Actuator | UP |
| Swagger UI | Disponible |
| Endpoint de vehículos | HTTP 200 |
| Pruebas de tráfico | 340 respuestas esperadas |
| Dashboard CloudWatch | 9 componentes |
| Alarmas CloudWatch | 3 configuradas y verificadas en OK |
| Artefactos de GitHub Actions | 5 |

La ejecución reportó una duración de 4 minutos y 38 segundos.

El job de despliegue reportó una duración de 3 minutos y 49 segundos.

Ejecución de referencia:

https://github.com/belruz/devops_2/actions/runs/49030235094

## 28. Despliegue histórico en AWS EC2

Durante la evaluación anterior se implementó un pipeline de CI/CD utilizando una instancia AWS EC2 Ubuntu, Docker Compose y GitHub Container Registry.

El workflow se conserva en:

```text
.github/workflows/deploy-ec2.yml
```

Este workflow se mantiene como registro del trabajo anterior y se ejecuta únicamente de forma manual mediante `workflow_dispatch`.

### Arquitectura anterior

```text
GitHub Actions
        |
        | Compilacion y pruebas
        | SonarQube Cloud
        | Construccion Docker
        v
GitHub Container Registry
        |
        | Conexion SSH
        v
AWS EC2 Ubuntu
        |
        v
Docker Compose
    |          |
    v          v
Vehiculos    MySQL 8
 :9004       :3306
```

### Proceso de despliegue anterior

1. Compilación del microservicio.
2. Ejecución de pruebas unitarias.
3. Análisis mediante SonarQube Cloud.
4. Construcción de la imagen Docker.
5. Publicación de la imagen en GHCR.
6. Conexión SSH a la instancia EC2.
7. Copia del archivo `compose.yaml`.
8. Configuración de variables de entorno.
9. Descarga de la imagen Docker.
10. Actualización de los contenedores.
11. Verificación del endpoint OpenAPI.

Los archivos de despliegue se mantenían en:

```text
/home/ubuntu/devops_2/
├── compose.yaml
└── .env
```

Comandos de administración:

```bash
cd /home/ubuntu/devops_2
docker compose ps
docker compose logs --tail=100 ms-vehiculos
```

El archivo `.env` se protegía mediante permisos restringidos.

### Comparación de las implementaciones

| Componente | Evaluación anterior | Implementación final |
|---|---|---|
| Infraestructura | AWS EC2 | Amazon ECS Fargate |
| Base de datos | MySQL en Docker Compose | Amazon RDS |
| Registro de imágenes | GHCR | Docker Hub |
| Despliegue | SSH y Docker Compose | Actualización del servicio ECS |
| Pruebas unitarias | Implementadas | Implementadas |
| Pruebas de aceptación | No automatizadas en el pipeline anterior | Automatizadas |
| Análisis de calidad | SonarQube Cloud | SonarQube Cloud |
| Escaneo Trivy | No implementado | Implementado |
| Aprobación de producción | No implementada | GitHub Environments |
| Balanceador | No implementado | Application Load Balancer |
| Rollback automático | No implementado | ECS Circuit Breaker |
| Monitorización CloudWatch | No implementada | Container Insights, dashboard y alarmas |

El workflow histórico no forma parte del despliegue automático actual y su conservación no implica que la infraestructura EC2 anterior continúe activa.

## 29. Trabajo realizado en evaluaciones anteriores

El proyecto integra conocimientos y actividades desarrollados durante la asignatura Ingeniería DevOps.

### Evaluación 1

Repositorio de referencia:

https://github.com/belruz/Biblioteca-Springboot

Trabajo relacionado con el desarrollo del proyecto Spring Boot y el uso de control de versiones.

### Evaluación 2

Repositorio:

https://github.com/belruz/devops_2

Implementación de un pipeline CI/CD mediante GitHub Actions, SonarQube Cloud, Docker, GitHub Container Registry y AWS EC2.

### Evaluación 3

Despliegue de una arquitectura de microservicios utilizando Amazon ECS, imágenes proporcionadas para la actividad, Service Connect y Amazon CloudWatch.

Se realizaron actividades de monitorización, generación de solicitudes y análisis de métricas.

La implementación final aplica los conocimientos de las evaluaciones anteriores al microservicio propio de vehículos.

## 30. Seguridad y limitaciones

### Controles implementados

- Credenciales almacenadas fuera del código fuente.
- Exclusión de archivos `.env` mediante `.gitignore`.
- Contenedor ejecutado con usuario sin privilegios.
- Quality Gate obligatorio.
- Escaneo de dependencias Maven.
- Escaneo de secretos.
- Escaneo de imágenes Docker.
- Bloqueo ante vulnerabilidades críticas.
- Pruebas de aceptación previas a la publicación y al despliegue.
- Imágenes identificadas mediante el SHA del commit.
- Despliegues restringidos a la rama `main`.
- Aprobación manual de producción.
- Credenciales AWS asociadas al entorno `production`.
- Contraseña de RDS almacenada en AWS Secrets Manager.
- Base de datos sin acceso público.
- Comunicación cifrada con MySQL mediante TLS.
- Cifrado del almacenamiento RDS.
- Security Groups separados por componente.
- Comprobaciones de salud.
- Rollback automático.
- Monitorización de recursos y disponibilidad mediante CloudWatch.

### Limitaciones del entorno académico

- Las credenciales temporales de AWS Academy deben renovarse cuando expiran.
- Los recursos AWS dependen de la disponibilidad y permisos del laboratorio.
- El acceso al balanceador utiliza HTTP y está restringido por dirección IP. No se implementó HTTPS.
- La conexión JDBC exige cifrado TLS, pero no realiza una verificación completa de la identidad del servidor mediante `VERIFY_IDENTITY`.
- Se mantiene una tarea ECS como capacidad deseada.
- La base de datos utiliza una configuración Single-AZ.
- No se implementó Auto Scaling.
- No se utilizaron Kubernetes ni Istio en el despliegue final.
- No se utilizó Service Connect en el despliegue final, dado que existe un único microservicio de aplicación conectado a RDS.
- La aprobación manual permite autorrevisión para facilitar la evaluación individual.
- Las alarmas no disponen de notificaciones SNS ni acciones automáticas.
- La política automatizada bloquea vulnerabilidades críticas; las demás severidades requieren revisión.
- La revisión del historial mediante Gitleaks complementa, pero no sustituye, una auditoría completa de seguridad y de los registros históricos de GitHub Actions.
- Las pruebas de tráfico realizadas no representan una prueba de capacidad máxima.
- Las etiquetas SHA proporcionan trazabilidad, pero no garantizan por sí solas la inmutabilidad del registro Docker.

## 31. Resumen del proyecto

El proyecto implementa un proceso de integración y entrega continua que incorpora control de versiones, compilación, pruebas unitarias, análisis de calidad, controles de seguridad, construcción de imágenes Docker, pruebas de aceptación y publicación en Docker Hub.

El despliegue en Amazon ECS se realiza automáticamente después de una aprobación manual mediante GitHub Environments.

La infraestructura incluye un Application Load Balancer, una base de datos Amazon RDS, almacenamiento de credenciales mediante AWS Secrets Manager y monitorización centralizada con Amazon CloudWatch.

La implementación permite verificar la trazabilidad de los despliegues, la estabilidad del servicio, la recuperación ante fallos y el comportamiento del microservicio mediante métricas, registros y alarmas.

## 32. Repositorios y enlaces de referencia

| Recurso | Enlace |
|---|---|
| Repositorio principal | https://github.com/belruz/devops_2 |
| Repositorio anterior | https://github.com/belruz/Biblioteca-Springboot |
| GitHub Actions | https://github.com/belruz/devops_2/actions |
| Docker Hub | https://hub.docker.com/r/belruz/ms-vehiculos |
| SonarQube Cloud | https://sonarcloud.io/dashboard?id=belruz_devops_2&branch=main |
| Ejecución exitosa de referencia | https://github.com/belruz/devops_2/actions/runs/49030235094 |

---

**Asignatura:** Ingeniería DevOps - DOY0101

**Institución:** Duoc UC

**Proyecto:** Microservicio de vehículos con CI/CD y despliegue en AWS
