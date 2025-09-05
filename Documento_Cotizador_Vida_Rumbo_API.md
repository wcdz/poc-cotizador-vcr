# 🏦 Documento Cotizador Vida Rumbo API

## 📋 Resumen Ejecutivo

El **Cotizador Vida Rumbo API** es un sistema de cotización de seguros desarrollado con arquitectura moderna y patrones de diseño avanzados. La aplicación proporciona servicios de cotización para múltiples productos de seguros con cálculos actuariales complejos y optimización automática.

### Características Principales
- ✅ **API REST** con FastAPI y documentación automática
- ✅ **Arquitectura Hexagonal** con Domain-Driven Design (DDD)
- ✅ **Patrón Strategy** para múltiples productos de seguros
- ✅ **Pipeline de Procesamiento** estructurado en 5 etapas
- ✅ **Optimización Actuarial** con algoritmos de bisección
- ✅ **Containerización** completa con Docker
- ✅ **Deploy automatizado** en Google Cloud Run

---

## 🛠️ Stack Tecnológico

| Categoría | Tecnología | Versión | Propósito |
|-----------|------------|---------|-----------|
| **Runtime** | Python | 3.11+ | Lenguaje principal |
| **Framework** | FastAPI | 0.104+ | API REST framework |
| **Server** | Uvicorn | 0.24+ | ASGI server |
| **Validación** | Pydantic | 2.4.2+ | Schemas y validación |
| **Configuración** | Pydantic Settings | 2.0.3+ | Gestión de configuración |
| **Variables** | Python-dotenv | 1.0.0+ | Variables de entorno |
| **Cálculos** | SciPy | 1.15.2+ | Optimización y cálculos científicos |
| **Contenedores** | Docker | Latest | Containerización |
| **CI/CD** | GitHub Actions | - | Automatización |
| **Deploy** | Google Cloud Run | - | Hosting serverless |

### Versiones Python Soportadas
- ✅ **Python 3.11** (Recomendado)
- ✅ **Python 3.12** (Compatible)

---

## 🏛️ Arquitectura del Sistema

### Arquitectura Hexagonal (Ports & Adapters)

El sistema implementa **Arquitectura Hexagonal** con clara separación de responsabilidades:

#### Capas Arquitectónicas

**🌐 Capa de Presentación (Ports)**
- REST API con FastAPI
- CORS middleware para integración frontend
- Documentación automática (Swagger/ReDoc)
- Validación de entrada con Pydantic

**🚀 Capa de Aplicación (Application Services)**
- CotizadorService: Orquestador principal
- Servicios específicos por dominio
- Inyección de dependencias

**🏛️ Capa de Dominio (Business Logic)**
- Entidades de negocio puras
- Servicios de dominio
- Value Objects
- Reglas de negocio encapsuladas

**💾 Capa de Infraestructura (Adapters)**
- Repositorios para acceso a datos
- Archivos JSON como fuente de datos
- Configuración externa

### Estructura del Proyecto

```
src/
├── 📁 api/                    # Capa de presentación (REST API)
│   ├── dependencies.py       # Inyección de dependencias
│   └── routes/               # Endpoints organizados por dominio
│       ├── cotizacion_router.py
│       ├── coleccion_cotizacion_router.py
│       ├── expuestos_mes_router.py
│       ├── gastos_router.py
│       └── margen_solvencia_router.py
│
├── 📁 models/                 # Modelos de datos y esquemas
│   ├── domain/               # 🏛️ DOMINIO - Lógica de negocio
│   │   ├── expuestos_mes.py
│   │   ├── flujo_resultado.py
│   │   ├── gastos.py
│   │   ├── margen_solvencia.py
│   │   ├── parametros_calculados.py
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
│   │   │       ├── validation_step.py
│   │   │       ├── parameter_loading_step.py
│   │   │       ├── actuarial_calculation_step.py
│   │   │       ├── optimization_step.py
│   │   │       └── response_building_step.py
│   │   └── strategies/      # Estrategias por producto
│   │       ├── rumbo_strategy.py
│   │       └── endosos_strategy.py
│   ├── expuestos_mes_service.py
│   ├── gastos_service.py
│   ├── flujo_resultado_service.py
│   ├── margen_solvencia_service.py
│   └── reserva_service.py
│
├── 📁 repositories/           # Acceso a datos
│   ├── parametros_repository.py
│   ├── tabla_mortalidad_repository.py
│   ├── tasa_interes_repository.py
│   ├── factores_pago_repository.py
│   └── periodos_cotizacion_repository.py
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
│   ├── margen_reserva.py
│   ├── redondeo_mensual.py
│   ├── tasa_interes_reserva.py
│   └── trea.py
│
├── 📁 utils/                  # Utilidades genéricas
│   ├── anios_meses.py
│   └── frecuencia_meses.py
│
└── 📁 middlewares/            # Middlewares personalizados
    └── jwt.py
```

---

## 🎯 Patrones de Diseño Implementados

### 1. Strategy Pattern - Múltiples Productos

**Problema:** Cada producto de seguro tiene lógica de cálculo diferente.

**Solución:** Strategy Pattern permite agregar nuevos productos sin modificar código existente.

```python
# Ejemplo de uso
cotizador = CotizadorService()

# Automáticamente selecciona RumboStrategy
cotizador.cotizar(rumbo_input)  

# Automáticamente selecciona EndososStrategy  
cotizador.cotizar(endosos_input)
```

**Productos Soportados:**
- ✅ **RUMBO**: Optimiza porcentaje de devolución
- ✅ **ENDOSOS**: Optimiza prima mensual
- 🔄 **VidaCash+**: En desarrollo

**Implementación:**
```python
class CotizadorService:
    def __init__(self):
        self.strategies = {
            TipoProducto.RUMBO: RumboStrategy(),
            TipoProducto.ENDOSOS: EndososStrategy(),
        }
    
    def cotizar(self, cotizacion_input: CotizacionInput) -> CotizacionOutput:
        strategy = self._get_strategy(cotizacion_input.producto)
        return strategy.execute(cotizacion_input)
```

### 2. Pipeline Pattern - Procesamiento Estructurado

**Problema:** Las cotizaciones requieren múltiples pasos complejos en orden específico.

**Solución:** Pipeline Pattern con Chain of Responsibility para procesamiento estructurado.

#### Los 5 Pasos del Pipeline:

1. **ValidationStep**: Valida datos de entrada
   - Validación de esquemas Pydantic
   - Verificación de rangos permitidos
   - Control de valores obligatorios

2. **ParameterLoadingStep**: Carga parámetros desde repositorios
   - Carga de parámetros desde archivos JSON
   - Inicialización de prima base
   - Configuración de contexto

3. **ActuarialCalculationStep**: Realiza cálculos actuariales
   - ExpuestosMes: Probabilidades de supervivencia
   - Gastos: Cálculo de gastos administrativos
   - FlujoResultado: Proyección de flujos de caja
   - Reserva: Cálculo de reservas técnicas
   - MargenSolvencia: Márgenes de solvencia

4. **OptimizationStep**: Ejecuta optimización específica del producto
   - RUMBO: Optimización del porcentaje de devolución
   - ENDOSOS: Optimización de la prima mensual
   - Algoritmo de bisección para VNA ≈ 0

5. **ResponseBuildingStep**: Construye respuesta final
   - Construcción de respuesta específica por producto
   - Actualización de parámetros calculados
   - Formateo de salida

**Implementación del Pipeline:**
```python
class CotizacionPipeline:
    def __init__(self):
        self.steps = self._build_pipeline()
    
    def _build_pipeline(self):
        validation = ValidationStep()
        parameter_loading = ParameterLoadingStep()
        actuarial_calculation = ActuarialCalculationStep()
        optimization = OptimizationStep()
        response_building = ResponseBuildingStep()
        
        # Encadenar los pasos
        validation.set_next(parameter_loading)\
                 .set_next(actuarial_calculation)\
                 .set_next(optimization)\
                 .set_next(response_building)
        
        return validation
```

### 3. Repository Pattern - Acceso a Datos

**Problema:** Acceso a diferentes fuentes de datos (JSON, futuras bases de datos).

**Solución:** Repository Pattern con interfaces abstractas.

```python
# Repositorios implementados
- ParametrosRepository: Parámetros de productos
- TasaInteresRepository: Tasas de interés
- TablaMoretalidadRepository: Tablas actuariales
- FactoresPagoRepository: Factores de frecuencia
- PeriodosCotizacionRepository: Períodos disponibles
```

**Ejemplo de implementación:**
```python
class ParametrosRepository(ABC):
    @abstractmethod
    def get_parametros_by_producto(self, producto: str) -> Dict[str, Any]:
        pass

class JsonParametrosRepository(ParametrosRepository):
    def get_parametros_by_producto(self, producto: str) -> Dict[str, Any]:
        # Implementación específica para JSON
        pass
```

### 4. Domain-Driven Design (DDD)

**Estructura del Dominio:**
- **Aggregates**: CotizacionContext como aggregate root
- **Value Objects**: ParametrosCalculados, ExpuestosMes, FlujoResultado
- **Domain Services**: Servicios específicos de cálculo actuarial
- **Entities**: Productos de seguros (Rumbo, Endosos)

**Ejemplo de Value Object:**
```python
@dataclass
class ParametrosCalculados:
    """Value Object que encapsula parámetros calculados"""
    adquisicion_fijo_poliza: float
    mantenimiento_poliza: float
    tasa_interes_mensual: float
    factor_pago: float
    tasa_frecuencia_seleccionada: float
    # ... otros campos
```

---

## ⚙️ Flujo de Procesamiento Detallado

### Pipeline de Cotización

```mermaid
flowchart TD
    START([🚀 Solicitud de Cotización]) --> INPUT[📥 CotizacionInput]
    INPUT --> STRAT{🎯 Strategy Selection}
    STRAT -->|RUMBO| RUMBO_STRAT[RumboStrategy]
    STRAT -->|ENDOSOS| ENDOSOS_STRAT[EndososStrategy]
    
    RUMBO_STRAT --> PIPELINE[⚙️ CotizacionPipeline]
    ENDOSOS_STRAT --> PIPELINE
    
    PIPELINE --> STEP1[📋 ValidationStep]
    STEP1 --> STEP2[📊 ParameterLoadingStep]
    STEP2 --> STEP3[🧮 ActuarialCalculationStep]
    STEP3 --> STEP4[🎯 OptimizationStep]
    STEP4 --> STEP5[📄 ResponseBuildingStep]
    STEP5 --> OUTPUT[📤 CotizacionOutput]
    OUTPUT --> END([✨ Cotización Completada])
```

### Contexto de Cotización

El `CotizacionContext` actúa como el aggregate root que contiene todos los datos del pipeline:

```python
@dataclass
class CotizacionContext:
    # Datos de entrada
    input: CotizacionInput
    
    # Parámetros cargados
    parametros_almacenados: Optional[ParametrosAlmacenados] = None
    parametros_calculados: Optional[ParametrosCalculados] = None
    tasas_interes_data: Optional[Dict[str, Any]] = None
    factores_pago: Optional[List[float]] = None
    
    # Datos calculados - Actuariales
    prima: float = 0.0
    suma_asegurada: float = 0.0
    expuestos_mes: Optional[List[float]] = None
    gastos: Optional[List[float]] = None
    
    # Datos de optimización
    porcentaje_devolucion_optimo: Optional[float] = None
    prima_optimizada: Optional[float] = None
    
    # Salida final
    output: Optional[CotizacionOutput] = None
```

---

## 📦 Productos de Seguros

### 1. Producto RUMBO

**Características:**
- **Variable de optimización**: Porcentaje de devolución
- **Prima**: Fija (proporcionada por usuario)
- **Objetivo**: Encontrar % de devolución óptimo donde VNA ≈ 0
- **Suma asegurada**: Fija (25,000 soles)

**Parámetros de entrada:**
```json
{
  "producto": "RUMBO",
  "parametros": {
    "edad_actuarial": 25,
    "periodo_vigencia": 14,
    "periodo_pago_primas": 14,
    "prima": 1500.0,
    "sexo": "M",
    "fumador": false,
    "frecuencia_pago_primas": "MENSUAL"
  }
}
```

**Algoritmo de optimización:**
- Algoritmo de bisección
- Rango inicial: 100% - 130%
- Límite máximo: 200%
- Tolerancia: 1e-6
- Máx iteraciones: 50

**Respuesta incluye:**
```json
{
  "rumbo": {
    "porcentaje_devolucion": "127.50",
    "trea": "8.75",
    "aporte_total": "21000.00",
    "ganancia_total": "2677.50",
    "devolucion_total": "23677.50",
    "rentabilidad": "12.75",
    "tabla_devolucion": "[100, 100, 100, ...]"
  }
}
```

### 2. Producto ENDOSOS

**Características:**
- **Variable de optimización**: Prima mensual
- **Porcentaje devolución**: Fijo (proporcionado por usuario)
- **Objetivo**: Encontrar prima óptima donde VNA ≈ 0
- **Suma asegurada**: Variable (proporcionada por usuario)

**Parámetros de entrada:**
```json
{
  "producto": "ENDOSOS",
  "parametros": {
    "edad_actuarial": 25,
    "periodo_vigencia": 14,
    "periodo_pago_primas": 14,
    "suma_asegurada": 150000,
    "sexo": "M",
    "porcentaje_devolucion": 150,
    "frecuencia_pago_primas": "MENSUAL"
  }
}
```

**Algoritmo de optimización:**
- Algoritmo de bisección
- Prima inicial: 20.0
- Prima máxima inicial: 4000.0
- Tolerancia: 0.01
- Máx iteraciones: 5000
- Precisión: 0.000001

**Respuesta incluye:**
```json
{
  "endosos": {
    "prima": "236.08",
    "ahorro_anual": "2833.02",
    "ahorro_acumulado_total": "39662.26",
    "ahorro_total_garantizado": "59493.39",
    "monto_coberturas_adicionales": "9999999999",
    "monto_fallecimiento": "9999999999",
    "tabla_devolucion": "[0.0, 0.0, 7.5, ...]"
  }
}
```

### 3. Producto VidaCash+ (En Desarrollo)

**Estado**: 🔄 Planificado para versión futura
**Características**: Por definir según requerimientos de negocio

---

*[Continúa en la siguiente parte del documento...]*
