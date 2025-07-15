# 🏦 Cotizador VCR - API de Seguros

[![Build and Deploy](https://github.com/tu-usuario/is-cotizador-vida-rumbo/actions/workflows/build-deploy.yaml/badge.svg)](https://github.com/tu-usuario/is-cotizador-vida-rumbo/actions/workflows/build-deploy.yaml)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.104+-green.svg)](https://fastapi.tiangolo.com)
[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://python.org)
[![Docker](https://img.shields.io/badge/Docker-Ready-blue.svg)](https://docker.com)

Sistema de cotización de seguros con cálculos actuariales avanzados y arquitectura moderna basada en microservicios.

## 📋 Descripción

El **Cotizador VCR** es una API REST desarrollada con **FastAPI** que proporciona servicios de cotización para diferentes productos de seguros. La aplicación utiliza **arquitectura hexagonal** con **patrón Strategy** y **Pipeline** para garantizar escalabilidad, mantenibilidad y alta performance.

### 🏗️ Características Principales

- ✅ **API REST** con documentación automática (Swagger/ReDoc)
- ✅ **Cálculos actuariales** complejos con SciPy
- ✅ **Arquitectura hexagonal** con Domain-Driven Design (DDD)
- ✅ **Patrón Strategy** para múltiples productos de seguros
- ✅ **Pipeline de procesamiento** para cálculos estructurados
- ✅ **Validación robusta** con Pydantic
- ✅ **Containerización** con Docker
- ✅ **CI/CD** automatizado con GitHub Actions
- ✅ **Deploy automático** a Google Cloud Run

## 🛠️ Tecnologías

| Categoría | Tecnología | Versión |
|-----------|------------|---------|
| **Backend** | FastAPI | 0.104+ |
| **Runtime** | Python | 3.11+ |
| **Server** | Uvicorn | 0.24+ |
| **Validación** | Pydantic | 2.4.2+ |
| **Cálculos** | SciPy | 1.15.2+ |
| **Contenedores** | Docker | Latest |
| **CI/CD** | GitHub Actions | - |
| **Deploy** | Google Cloud Run | - |

## 🏛️ Arquitectura

### Estructura del Proyecto

```
src/
├── 📁 api/                    # Capa de presentación (REST API)
│   ├── dependencies.py       # Inyección de dependencias
│   └── routes/               # Endpoints organizados por dominio
│       ├── cotizacion_router.py
│       ├── coleccion_cotizacion_router.py
│       ├── expuestos_mes_router.py
│       └── gastos_router.py
│
├── 📁 models/                 # Modelos de datos y esquemas
│   ├── domain/               # 🏛️ DOMINIO - Lógica de negocio
│   │   ├── expuestos_mes.py
│   │   ├── flujo_resultado.py
│   │   ├── gastos.py
│   │   ├── margen_solvencia.py
│   │   └── reserva.py
│   ├── products/             # Productos de seguros
│   │   ├── rumbo/           # Producto RUMBO
│   │   ├── endosos/         # Producto ENDOSOS
│   │   └── vidacashplus/    # Producto VidaCash+ (futuro)
│   └── schemas/             # Esquemas Pydantic para validación
│
├── 📁 services/               # 🚀 SERVICIOS DE APLICACIÓN
│   ├── cotizacion/           # Servicio principal de cotizaciones
│   │   ├── cotizador_service.py
│   │   ├── pipeline/         # Pipeline de procesamiento
│   │   │   ├── cotizacion_pipeline.py
│   │   │   ├── cotizacion_context.py
│   │   │   └── steps/       # Pasos del pipeline
│   │   └── strategies/      # Estrategias por producto
│   │       ├── rumbo_strategy.py
│   │       └── endosos_strategy.py
│   ├── expuestos_mes_service.py
│   ├── gastos_service.py
│   └── reserva_service.py
│
├── 📁 repositories/           # Acceso a datos
│   ├── parametros_repository.py
│   ├── tabla_mortalidad_repository.py
│   └── tasa_interes_repository.py
│
├── 📁 core/                   # Configuración y elementos centrales
│   ├── config.py             # Configuraciones de la aplicación
│   ├── constants.py          # Constantes del dominio
│   └── security.py           # Seguridad y autenticación
│
├── 📁 common/                 # Enums y tipos comunes
│   ├── frecuencia_pago.py
│   ├── moneda.py
│   ├── sexo.py
│   └── tipo_producto.py
│
├── 📁 helpers/                # Utilidades específicas del negocio
│   ├── caducidad_mensual.py
│   ├── tasa_interes_reserva.py
│   └── trea.py
│
└── 📁 utils/                  # Utilidades genéricas
    ├── anios_meses.py
    └── frecuencia_meses.py
```

### 🎯 Patrones de Diseño Implementados

#### 1. **Strategy Pattern** - Múltiples Productos
```python
# Diferentes estrategias para cada producto
cotizador_service.cotizar(rumbo_input)    # → RumboStrategy
cotizador_service.cotizar(endosos_input)  # → EndososStrategy
```

#### 2. **Pipeline Pattern** - Procesamiento Estructurado
```python
# Pipeline de 5 pasos para cada cotización
ValidationStep → ParameterLoadingStep → ActuarialCalculationStep → OptimizationStep → ResponseBuildingStep
```

#### 3. **Repository Pattern** - Acceso a Datos
```python
# Repositorios específicos para cada fuente de datos
ParametrosRepository, TasaInteresRepository, TablaMoretalidadRepository
```

## 🚀 API Endpoints

### Base URL
- **Desarrollo:** `http://localhost:8080`
- **Producción:** `https://tu-cloud-run-url.com`

### 📊 Endpoints Principales

#### 1. Cotización Individual
```http
POST /api/v1/productos/cotizar
```

**Ejemplo RUMBO:**
```json
{
  "producto": "RUMBO",
  "parametros": {
    "edad_actuarial": 25,
    "moneda": "PEN",
    "periodo_vigencia": 15,
    "periodo_pago_primas": 10,
    "suma_asegurada": 250000,
    "sexo": "M",
    "frecuencia_pago_primas": "ANUAL",
    "prima": 12000
  }
}
```

**Ejemplo ENDOSOS:**
```json
{
  "producto": "ENDOSOS",
  "parametros": {
    "edad_actuarial": 30,
    "moneda": "USD",
    "periodo_vigencia": 20,
    "suma_asegurada": 300000,
    "sexo": "F",
    "frecuencia_pago_primas": "SEMESTRAL",
    "porcentaje_devolucion": 85
  }
}
```

#### 2. Colección de Cotizaciones
```http
POST /api/v1/productos/coleccion-cotizacion
```
Obtiene cotizaciones para múltiples períodos automáticamente.

#### 3. Cálculos Actuariales
```http
POST /api/v1/expuestos/calcular
POST /api/v1/expuestos/proyectar
```

### 📚 Documentación Interactiva

Una vez iniciada la aplicación:

- **Swagger UI:** `/docs`
- **ReDoc:** `/redoc`
- **OpenAPI Schema:** `/openapi.json`

## 🔧 Instalación y Configuración

### Prerrequisitos

- **Python 3.11+**
- **Docker** (para containerización)
- **Git**

### 1. Clonar el Repositorio

```bash
git clone https://github.com/tu-usuario/is-cotizador-vida-rumbo.git
cd is-cotizador-vida-rumbo
```

### 2. Entorno Virtual

```bash
# Crear entorno virtual
python -m venv venv

# Activar entorno virtual
# Windows
source venv/Scripts/activate
# macOS/Linux
source venv/bin/activate
```

### 3. Instalar Dependencias

```bash
# Instalar dependencias
pip install -r requirements.txt

# Instalar proyecto en modo desarrollo
pip install -e .
```

### 4. Variables de Entorno

Crear archivo `.env` basado en el ejemplo:

```bash
# Configuración del Entorno
ENVIRONMENT=development
DEBUG=true
PORT=8080
LOG_LEVEL=INFO

# Configuración de CORS
CORS_ORIGINS=http://localhost:3000,http://localhost:8080

# Configuración de la API
API_V1_STR=/api/v1
PROJECT_NAME=Cotizador VCR API
```

## 🏃‍♂️ Ejecución

### Desarrollo Local

```bash
# Método recomendado
python src/main.py

# Alternativo con uvicorn
uvicorn src.main:app --reload --host 0.0.0.0 --port 8080
```

### Docker

```bash
# Construir imagen
docker build -t cotizador-vcr .

# Ejecutar contenedor
docker run -p 8080:8080 cotizador-vcr
```

La aplicación estará disponible en: `http://localhost:8080`

## 🧪 Testing

### Pruebas Manuales

```bash
# Healthcheck
curl http://localhost:8080/

# Cotización RUMBO
curl -X POST "http://localhost:8080/api/v1/productos/cotizar" \
  -H "Content-Type: application/json" \
  -d '{
    "producto": "RUMBO",
    "parametros": {
      "edad_actuarial": 25,
      "prima": 10000,
      "sexo": "M"
    }
  }'
```

## 🚀 Deploy y CI/CD

### GitHub Actions

El proyecto incluye pipeline automatizado de CI/CD:

```yaml
# .github/workflows/build-deploy.yaml
- Build automático en push a main/test/dev
- Deploy automático a Google Cloud Run
- Autenticación con Workload Identity
- Push a Google Artifact Registry
```

### Variables de Entorno Requeridas

Configurar en GitHub Secrets:

```bash
WIF_PROVIDER_VIDA              # Workload Identity Provider
WIF_SERVICE_ACCOUNT_VIDA       # Service Account de Google Cloud
GCP_ARTIFACT_REPOSITORY        # Nombre del Artifact Registry
GCP_REGION                     # Región de despliegue (ej: us-central1)
```

### Deploy Manual

```bash
# Construir y hacer push a registry
docker build -t us-docker.pkg.dev/PROJECT/REPO/cotizador-vcr .
docker push us-docker.pkg.dev/PROJECT/REPO/cotizador-vcr

# Deploy a Cloud Run
gcloud run deploy cotizador-vcr \
  --image us-docker.pkg.dev/PROJECT/REPO/cotizador-vcr \
  --platform managed \
  --region us-central1 \
  --port 8080
```

## 📊 Productos Soportados

### 1. RUMBO 🎯
- **Entrada:** Prima fija
- **Salida:** Porcentaje de devolución y TREA
- **Características:** Cálculos de optimización avanzados

### 2. ENDOSOS 📋
- **Entrada:** Porcentaje de devolución
- **Salida:** Prima calculada y TREA
- **Características:** Validaciones específicas de producto

### 3. VidaCash+ 💰 (Próximamente)
- **Estado:** En desarrollo
- **Características:** Por definir

## 🔒 Seguridad

- ✅ Contenedor con usuario no-root
- ✅ Variables de entorno para configuraciones sensibles
- ✅ CORS configurable por entorno
- ✅ Validación estricta de entrada con Pydantic
- ✅ Healthcheck integrado

## 📈 Performance

- ✅ **Cacheo** con `@lru_cache` en configuraciones
- ✅ **Validación rápida** con Pydantic
- ✅ **Pipeline optimizado** para cálculos secuenciales
- ✅ **Imagen Docker** ligera (Python slim)

## 🤝 Desarrollo

### Agregar Nuevo Producto

1. **Crear estrategia:**
```python
# src/services/cotizacion/strategies/nuevo_producto_strategy.py
class NuevoProductoStrategy(CotizacionStrategy):
    def execute(self, input: CotizacionInput) -> CotizacionOutput:
        # Implementar lógica específica
        pass
```

2. **Registrar en el servicio:**
```python
# src/services/cotizacion/cotizador_service.py
self.strategies[TipoProducto.NUEVO] = NuevoProductoStrategy()
```

### Estructura de Commit

```bash
git commit -m "feat(productos): agregar estrategia para VidaCash+"
git commit -m "fix(rumbo): corregir cálculo de TREA"
git commit -m "docs(readme): actualizar documentación de API"
```

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

**William Elisban Chávez Díaz**
- 📧 Email: [wcdz.dev@gmail.com](mailto:wcdz.dev@gmail.com)
- 🐙 GitHub: [@wcdz](https://github.com/wcdz)
- 💼 LinkedIn: [William Chávez](https://linkedin.com/in/wcdz)

---

⭐ **¡Dale una estrella al repo si te ha sido útil!** ⭐
