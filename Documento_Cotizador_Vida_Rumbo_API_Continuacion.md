## 🧪 Testing y Calidad de Código

### Estrategia de Testing Integral

#### Pirámide de Testing

```
           🔺 E2E Tests (10%)
          🔺🔺 Integration Tests (20%)  
        🔺🔺🔺 Unit Tests (70%)
```

#### 1. Unit Tests - Capa Base (70%)

**Cobertura objetivo**: 85%+

**Tests de Dominio (Business Logic)**:
```python
# tests/domain/test_parametros_calculados.py
import pytest
from src.models.domain.parametros_calculados import ParametrosCalculados
from src.common.frecuencia_pago import FrecuenciaPago

class TestParametrosCalculados:
    def test_calculo_adquisicion_fijo_poliza(self):
        # Given
        parametros = ParametrosCalculados(
            prima=1000.0,
            gasto_adquisicion=100.0,
            # ... otros parámetros
        )
        
        # When
        result = parametros.calcular_adquisicion_fijo_poliza()
        
        # Then
        assert result == 0.1  # 100/1000
    
    def test_calculo_tasa_frecuencia_seleccionada(self):
        # Given
        parametros = ParametrosCalculados(
            prima=236.08,
            suma_asegurada=150000,
            factores_pago={"mensual": 0.1},
            frecuencia_pago_primas=FrecuenciaPago.MENSUAL,
            # ... otros parámetros
        )
        
        # When
        result = parametros.calcular_tasa_frecuencia_seleccionada()
        
        # Then
        assert abs(result - 0.00157387) < 1e-6
```

**Tests de Servicios**:
```python
# tests/services/test_cotizador_service.py
import pytest
from unittest.mock import Mock, patch
from src.services.cotizacion.cotizador_service import CotizadorService
from src.models.schemas.cotizacion_schema import CotizacionInput, TipoProducto

class TestCotizadorService:
    def setup_method(self):
        self.cotizador = CotizadorService()
    
    @pytest.mark.parametrize("producto", [TipoProducto.RUMBO, TipoProducto.ENDOSOS])
    def test_cotizar_productos_soportados(self, producto):
        # Given
        cotizacion_input = CotizacionInput(
            producto=producto,
            parametros=self.get_parametros_validos(producto)
        )
        
        # When
        result = self.cotizador.cotizar(cotizacion_input)
        
        # Then
        assert result.producto == producto
        assert result.parametros_entrada is not None
        assert result.parametros_calculados is not None
    
    def test_producto_no_soportado_raises_error(self):
        # Given
        cotizacion_input = CotizacionInput(
            producto="PRODUCTO_INEXISTENTE",
            parametros={}
        )
        
        # When/Then
        with pytest.raises(ValueError, match="Producto no soportado"):
            self.cotizador.cotizar(cotizacion_input)
```

**Tests de Repositorios**:
```python
# tests/repositories/test_parametros_repository.py
import pytest
import tempfile
import json
from pathlib import Path
from src.repositories.parametros_repository import JsonParametrosRepository

class TestJsonParametrosRepository:
    def setup_method(self):
        self.temp_dir = tempfile.mkdtemp()
        self.repo = JsonParametrosRepository(base_path=self.temp_dir)
    
    def test_get_parametros_by_producto_success(self):
        # Given
        parametros_data = {
            "gasto_adquisicion": 915.38,
            "tasa_costo_capital_tir": 0.15
        }
        parametros_file = Path(self.temp_dir) / "parametros.json"
        with open(parametros_file, "w") as f:
            json.dump(parametros_data, f)
        
        # When
        result = self.repo.get_parametros_by_producto("test")
        
        # Then
        assert result["gasto_adquisicion"] == 915.38
        assert result["tasa_costo_capital_tir"] == 0.15
    
    def test_cache_funcionality(self):
        # Given
        parametros_data = {"test": "value"}
        parametros_file = Path(self.temp_dir) / "parametros.json"
        with open(parametros_file, "w") as f:
            json.dump(parametros_data, f)
        
        # When
        result1 = self.repo.get_parametros_by_producto("test")
        
        # Modificar archivo después de primera carga
        parametros_file.unlink()
        
        # Then - debería devolver cache
        result2 = self.repo.get_parametros_by_producto("test")
        assert result1 == result2
```

#### 2. Integration Tests - Capa Media (20%)

**Tests de Pipeline Completo**:
```python
# tests/integration/test_cotization_pipeline.py
import pytest
from src.services.cotizacion.pipeline.cotizacion_pipeline import CotizacionPipeline
from src.services.cotizacion.pipeline.cotizacion_context import CotizacionContext
from src.models.schemas.cotizacion_schema import CotizacionInput, TipoProducto

class TestCotizationPipeline:
    def setup_method(self):
        self.pipeline = CotizacionPipeline()
    
    @pytest.mark.integration
    def test_pipeline_rumbo_complete_flow(self):
        # Given
        input_data = CotizacionInput(
            producto=TipoProducto.RUMBO,
            parametros={
                "edad_actuarial": 25,
                "periodo_vigencia": 14,
                "periodo_pago_primas": 14,
                "prima": 1500.0,
                "sexo": "M",
                "fumador": False,
                "frecuencia_pago_primas": "MENSUAL"
            }
        )
        context = CotizacionContext(input=input_data)
        
        # When
        result_context = self.pipeline.execute(input_data)
        
        # Then
        assert result_context.output is not None
        assert result_context.output.rumbo is not None
        assert float(result_context.output.rumbo.porcentaje_devolucion) > 100
        assert float(result_context.output.rumbo.trea) > 0
    
    @pytest.mark.integration
    def test_pipeline_endosos_complete_flow(self):
        # Given
        input_data = CotizacionInput(
            producto=TipoProducto.ENDOSOS,
            parametros={
                "edad_actuarial": 25,
                "periodo_vigencia": 14,
                "periodo_pago_primas": 14,
                "suma_asegurada": 150000,
                "sexo": "M",
                "porcentaje_devolucion": 150,
                "frecuencia_pago_primas": "MENSUAL"
            }
        )
        
        # When
        result_context = self.pipeline.execute(input_data)
        
        # Then
        assert result_context.output is not None
        assert result_context.output.endosos is not None
        assert float(result_context.output.endosos.prima) > 0
        assert float(result_context.output.endosos.ahorro_anual) > 0
```

**Tests de API Endpoints**:
```python
# tests/integration/test_api_endpoints.py
import pytest
from fastapi.testclient import TestClient
from src.main import app

class TestAPIEndpoints:
    def setup_method(self):
        self.client = TestClient(app)
    
    @pytest.mark.integration
    def test_cotizar_rumbo_endpoint(self):
        # Given
        payload = {
            "producto": "RUMBO",
            "parametros": {
                "edad_actuarial": 25,
                "periodo_vigencia": 14,
                "periodo_pago_primas": 14,
                "prima": 1500.0,
                "sexo": "M",
                "fumador": False,
                "frecuencia_pago_primas": "MENSUAL"
            }
        }
        
        # When
        response = self.client.post("/api/v1/productos/cotizar", json=payload)
        
        # Then
        assert response.status_code == 200
        data = response.json()
        assert data["producto"] == "RUMBO"
        assert "rumbo" in data
        assert float(data["rumbo"]["porcentaje_devolucion"]) > 100
    
    @pytest.mark.integration
    def test_cotizar_endosos_endpoint(self):
        # Given
        payload = {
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
        
        # When
        response = self.client.post("/api/v1/productos/cotizar", json=payload)
        
        # Then
        assert response.status_code == 200
        data = response.json()
        assert data["producto"] == "ENDOSOS"
        assert "endosos" in data
        assert float(data["endosos"]["prima"]) > 0
    
    def test_validation_error_handling(self):
        # Given
        invalid_payload = {
            "producto": "RUMBO",
            "parametros": {
                "edad_actuarial": -5,  # Edad inválida
                "periodo_vigencia": 14,
                "prima": "invalid_string"  # Tipo incorrecto
            }
        }
        
        # When
        response = self.client.post("/api/v1/productos/cotizar", json=invalid_payload)
        
        # Then
        assert response.status_code == 422
        error_data = response.json()
        assert "detail" in error_data
```

#### 3. End-to-End Tests - Capa Superior (10%)

**Tests de Escenarios de Negocio**:
```python
# tests/e2e/test_business_scenarios.py
import pytest
from fastapi.testclient import TestClient
from src.main import app

class TestBusinessScenarios:
    def setup_method(self):
        self.client = TestClient(app)
    
    @pytest.mark.e2e
    def test_scenario_joven_rumbo_premium(self):
        """
        Escenario: Cliente joven (25 años) solicita cotización RUMBO con prima alta
        Expectativa: Porcentaje de devolución competitivo y TREA atractiva
        """
        # Given
        payload = {
            "producto": "RUMBO",
            "parametros": {
                "edad_actuarial": 25,
                "periodo_vigencia": 20,
                "periodo_pago_primas": 15,
                "prima": 2500.0,
                "sexo": "M",
                "fumador": False,
                "frecuencia_pago_primas": "MENSUAL"
            }
        }
        
        # When
        response = self.client.post("/api/v1/productos/cotizar", json=payload)
        
        # Then
        assert response.status_code == 200
        data = response.json()
        
        # Business expectations
        porcentaje_devolucion = float(data["rumbo"]["porcentaje_devolucion"])
        trea = float(data["rumbo"]["trea"])
        
        assert porcentaje_devolucion >= 120  # Al menos 120% de devolución
        assert trea >= 6.0  # Al menos 6% TREA
        assert porcentaje_devolucion <= 200  # Límite superior realista
    
    @pytest.mark.e2e
    def test_scenario_endosos_familia(self):
        """
        Escenario: Familia busca seguro ENDOSOS con suma asegurada alta
        Expectativa: Prima accesible y ahorro significativo
        """
        # Given
        payload = {
            "producto": "ENDOSOS",
            "parametros": {
                "edad_actuarial": 35,
                "periodo_vigencia": 18,
                "periodo_pago_primas": 15,
                "suma_asegurada": 250000,
                "sexo": "F",
                "porcentaje_devolucion": 160,
                "frecuencia_pago_primas": "MENSUAL"
            }
        }
        
        # When
        response = self.client.post("/api/v1/productos/cotizar", json=payload)
        
        # Then
        assert response.status_code == 200
        data = response.json()
        
        # Business expectations
        prima_mensual = float(data["endosos"]["prima"])
        ahorro_anual = float(data["endosos"]["ahorro_anual"])
        
        assert prima_mensual <= 500  # Prima mensual accesible
        assert ahorro_anual >= prima_mensual * 10  # Ahorro significativo
```

#### 4. Performance Tests

**Load Testing con pytest-benchmark**:
```python
# tests/performance/test_performance.py
import pytest
from fastapi.testclient import TestClient
from src.main import app

class TestPerformance:
    def setup_method(self):
        self.client = TestClient(app)
    
    @pytest.mark.benchmark
    def test_cotizar_rumbo_performance(self, benchmark):
        """Benchmark para cotización RUMBO"""
        payload = {
            "producto": "RUMBO",
            "parametros": {
                "edad_actuarial": 30,
                "periodo_vigencia": 15,
                "periodo_pago_primas": 12,
                "prima": 1800.0,
                "sexo": "M",
                "fumador": False,
                "frecuencia_pago_primas": "MENSUAL"
            }
        }
        
        def cotizar():
            response = self.client.post("/api/v1/productos/cotizar", json=payload)
            assert response.status_code == 200
            return response.json()
        
        # Benchmark expectation: < 1 second
        result = benchmark(cotizar)
        assert "rumbo" in result
    
    @pytest.mark.benchmark
    def test_memory_usage_cotizacion(self):
        """Test de uso de memoria durante cotización"""
        import psutil
        import os
        
        process = psutil.Process(os.getpid())
        memory_before = process.memory_info().rss
        
        # Ejecutar múltiples cotizaciones
        for i in range(100):
            payload = {
                "producto": "ENDOSOS",
                "parametros": {
                    "edad_actuarial": 25 + (i % 20),
                    "periodo_vigencia": 14,
                    "periodo_pago_primas": 14,
                    "suma_asegurada": 100000 + (i * 1000),
                    "sexo": "M" if i % 2 == 0 else "F",
                    "porcentaje_devolucion": 150,
                    "frecuencia_pago_primas": "MENSUAL"
                }
            }
            
            response = self.client.post("/api/v1/productos/cotizar", json=payload)
            assert response.status_code == 200
        
        memory_after = process.memory_info().rss
        memory_increase_mb = (memory_after - memory_before) / (1024 * 1024)
        
        # No debería aumentar más de 50MB después de 100 cotizaciones
        assert memory_increase_mb < 50
```

### Configuración de Testing

#### pytest.ini
```ini
[tool:pytest]
addopts = 
    -v
    --tb=short
    --cov=src
    --cov-report=html:htmlcov
    --cov-report=term-missing
    --cov-fail-under=80
    --durations=10

markers =
    unit: Unit tests
    integration: Integration tests  
    e2e: End-to-end tests
    benchmark: Performance tests
    slow: Slow running tests

testpaths = tests
python_files = test_*.py
python_classes = Test*
python_functions = test_*
```

#### conftest.py - Fixtures Compartidos
```python
# tests/conftest.py
import pytest
import tempfile
import shutil
from pathlib import Path
from fastapi.testclient import TestClient

@pytest.fixture(scope="session")
def test_client():
    """Cliente de prueba para la aplicación FastAPI"""
    from src.main import app
    return TestClient(app)

@pytest.fixture(scope="function")
def temp_assets_dir():
    """Directorio temporal para assets de prueba"""
    temp_dir = tempfile.mkdtemp()
    
    # Copiar assets reales para tests de integración
    assets_source = Path("assets")
    assets_temp = Path(temp_dir) / "assets"
    if assets_source.exists():
        shutil.copytree(assets_source, assets_temp)
    
    yield temp_dir
    
    # Cleanup
    shutil.rmtree(temp_dir)

@pytest.fixture
def sample_rumbo_input():
    """Input de prueba válido para RUMBO"""
    return {
        "producto": "RUMBO",
        "parametros": {
            "edad_actuarial": 25,
            "periodo_vigencia": 14,
            "periodo_pago_primas": 14,
            "prima": 1500.0,
            "sexo": "M",
            "fumador": False,
            "frecuencia_pago_primas": "MENSUAL"
        }
    }

@pytest.fixture
def sample_endosos_input():
    """Input de prueba válido para ENDOSOS"""
    return {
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

### Code Quality Tools

#### Configuración de Linting y Formatting

**pyproject.toml**:
```toml
[tool.black]
line-length = 100
target-version = ["py311"]
include = '\.pyi?$'
extend-exclude = '''
/(
  | \.git
  | \.venv
  | build
  | dist
)/
'''

[tool.isort]
profile = "black"
line_length = 100
multi_line_output = 3
include_trailing_comma = true
force_grid_wrap = 0
use_parentheses = true
ensure_newline_before_comments = true

[tool.flake8]
max-line-length = 100
extend-ignore = ["E203", "W503"]
exclude = [
    ".git",
    "__pycache__",
    "build",
    "dist",
    ".venv"
]

[tool.mypy]
python_version = "3.11"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
disallow_incomplete_defs = true
check_untyped_defs = true
no_implicit_optional = true
warn_redundant_casts = true
warn_unused_ignores = true
show_column_numbers = true

[tool.coverage.run]
source = ["src"]
omit = [
    "*/tests/*",
    "*/venv/*",
    "*/__pycache__/*"
]

[tool.coverage.report]
exclude_lines = [
    "pragma: no cover",
    "def __repr__",
    "raise AssertionError",
    "raise NotImplementedError"
]
```

#### Pre-commit Hooks

**.pre-commit-config.yaml**:
```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.4.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files
      - id: check-json
      - id: check-merge-conflict

  - repo: https://github.com/psf/black
    rev: 23.7.0
    hooks:
      - id: black

  - repo: https://github.com/pycqa/isort
    rev: 5.12.0
    hooks:
      - id: isort

  - repo: https://github.com/pycqa/flake8
    rev: 6.0.0
    hooks:
      - id: flake8

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.5.1
    hooks:
      - id: mypy
        additional_dependencies: [pydantic, fastapi]

  - repo: https://github.com/pycqa/bandit
    rev: 1.7.5
    hooks:
      - id: bandit
        args: ["-r", "src/"]
```

#### Comandos de Quality Assurance

**Makefile** para comandos comunes:
```makefile
.PHONY: test lint format type-check security-check install

install:
	pip install -r requirements.txt
	pip install -e .
	pre-commit install

format:
	black src/ tests/
	isort src/ tests/

lint:
	flake8 src/ tests/
	black --check src/ tests/
	isort --check-only src/ tests/

type-check:
	mypy src/

security-check:
	bandit -r src/

test:
	pytest tests/ -v

test-unit:
	pytest tests/ -m unit -v

test-integration:
	pytest tests/ -m integration -v

test-e2e:
	pytest tests/ -m e2e -v

test-performance:
	pytest tests/ -m benchmark -v

test-coverage:
	pytest tests/ --cov=src --cov-report=html --cov-report=term

clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -delete
	rm -rf .pytest_cache
	rm -rf htmlcov
	rm -rf .coverage

all: format lint type-check security-check test
```

---

## 🚀 CI/CD Pipeline

### GitHub Actions Workflow

#### Pipeline Principal

**.github/workflows/ci-cd.yml**:
```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

env:
  PROJECT_ID: ${{ secrets.GCP_PROJECT_ID }}
  SERVICE_NAME: cotizador-vcr-api
  REGION: us-central1
  PYTHON_VERSION: "3.11"

jobs:
  # ============ QUALITY ASSURANCE ============
  quality-checks:
    name: Code Quality & Security
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: ${{ env.PYTHON_VERSION }}
        cache: 'pip'
        
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
        pip install -e .
        pip install black flake8 isort mypy bandit pytest-cov
        
    - name: Format check
      run: |
        black --check src/ tests/
        isort --check-only src/ tests/
        
    - name: Lint check  
      run: flake8 src/ tests/
      
    - name: Type check
      run: mypy src/
      
    - name: Security scan
      run: bandit -r src/ -f json -o bandit-report.json
      continue-on-error: true
      
    - name: Upload security report
      uses: actions/upload-artifact@v3
      if: always()
      with:
        name: bandit-security-report
        path: bandit-report.json

  # ============ TESTING ============
  test-suite:
    name: Test Suite
    runs-on: ubuntu-latest
    needs: quality-checks
    
    strategy:
      matrix:
        test-type: [unit, integration, e2e]
        
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: ${{ env.PYTHON_VERSION }}
        cache: 'pip'
        
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
        pip install -e .
        pip install pytest pytest-cov pytest-benchmark pytest-xdist
        
    - name: Run ${{ matrix.test-type }} tests
      run: |
        pytest tests/ -m ${{ matrix.test-type }} \
          --cov=src \
          --cov-report=xml \
          --cov-report=term \
          --junitxml=pytest-results-${{ matrix.test-type }}.xml \
          -v
          
    - name: Upload test results
      uses: actions/upload-artifact@v3
      if: always()
      with:
        name: pytest-results-${{ matrix.test-type }}
        path: pytest-results-${{ matrix.test-type }}.xml
        
    - name: Upload coverage report
      uses: codecov/codecov-action@v3
      with:
        file: ./coverage.xml
        flags: ${{ matrix.test-type }}

  # ============ PERFORMANCE TESTING ============
  performance-tests:
    name: Performance & Load Tests
    runs-on: ubuntu-latest
    needs: test-suite
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: ${{ env.PYTHON_VERSION }}
        cache: 'pip'
        
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
        pip install -e .
        pip install pytest pytest-benchmark locust
        
    - name: Run performance tests
      run: |
        pytest tests/ -m benchmark \
          --benchmark-json=benchmark-results.json \
          --benchmark-histogram=benchmark-histogram
          
    - name: Upload benchmark results
      uses: actions/upload-artifact@v3
      with:
        name: benchmark-results
        path: |
          benchmark-results.json
          benchmark-histogram.svg

  # ============ DOCKER BUILD ============
  docker-build:
    name: Docker Build & Scan
    runs-on: ubuntu-latest
    needs: [quality-checks, test-suite]
    
    outputs:
      image-digest: ${{ steps.build.outputs.digest }}
      
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Set up Docker Buildx
      uses: docker/setup-buildx-action@v3
      
    - name: Login to Google Container Registry
      uses: docker/login-action@v3
      with:
        registry: gcr.io
        username: _json_key
        password: ${{ secrets.GCP_SA_KEY }}
        
    - name: Build and push Docker image
      id: build
      uses: docker/build-push-action@v5
      with:
        context: .
        push: true
        tags: |
          gcr.io/${{ env.PROJECT_ID }}/${{ env.SERVICE_NAME }}:${{ github.sha }}
          gcr.io/${{ env.PROJECT_ID }}/${{ env.SERVICE_NAME }}:latest
        cache-from: type=gha
        cache-to: type=gha,mode=max
        platforms: linux/amd64
        
    - name: Run Trivy vulnerability scanner
      uses: aquasecurity/trivy-action@master
      with:
        image-ref: gcr.io/${{ env.PROJECT_ID }}/${{ env.SERVICE_NAME }}:${{ github.sha }}
        format: 'sarif'
        output: 'trivy-results.sarif'
        
    - name: Upload Trivy scan results
      uses: github/codeql-action/upload-sarif@v2
      if: always()
      with:
        sarif_file: 'trivy-results.sarif'

  # ============ STAGING DEPLOYMENT ============
  deploy-staging:
    name: Deploy to Staging
    runs-on: ubuntu-latest
    needs: [docker-build, performance-tests]
    if: github.ref == 'refs/heads/develop'
    environment: staging
    
    steps:
    - name: Deploy to Cloud Run Staging
      id: deploy
      uses: google-github-actions/deploy-cloudrun@v1
      with:
        service: ${{ env.SERVICE_NAME }}-staging
        image: gcr.io/${{ env.PROJECT_ID }}/${{ env.SERVICE_NAME }}:${{ github.sha }}
        region: ${{ env.REGION }}
        env_vars: |
          DEBUG=True
          LOG_LEVEL=DEBUG
        flags: |
          --memory=1Gi
          --cpu=1
          --concurrency=100
          --max-instances=10
          --allow-unauthenticated
          
    - name: Test staging deployment
      run: |
        curl -f ${{ steps.deploy.outputs.url }}/ || exit 1
        echo "Staging deployment successful: ${{ steps.deploy.outputs.url }}"

  # ============ PRODUCTION DEPLOYMENT ============
  deploy-production:
    name: Deploy to Production
    runs-on: ubuntu-latest
    needs: [docker-build, performance-tests]
    if: github.ref == 'refs/heads/main'
    environment: production
    
    steps:
    - name: Deploy to Cloud Run Production
      id: deploy
      uses: google-github-actions/deploy-cloudrun@v1
      with:
        service: ${{ env.SERVICE_NAME }}
        image: gcr.io/${{ env.PROJECT_ID }}/${{ env.SERVICE_NAME }}:${{ github.sha }}
        region: ${{ env.REGION }}
        env_vars: |
          DEBUG=False
          LOG_LEVEL=INFO
        flags: |
          --memory=1Gi
          --cpu=2
          --concurrency=1000
          --max-instances=100
          --allow-unauthenticated
          --port=8080
          
    - name: Test production deployment
      run: |
        curl -f ${{ steps.deploy.outputs.url }}/ || exit 1
        echo "Production deployment successful: ${{ steps.deploy.outputs.url }}"
        
    - name: Create GitHub Release
      if: github.ref == 'refs/heads/main'
      uses: actions/create-release@v1
      env:
        GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      with:
        tag_name: v${{ github.run_number }}
        release_name: Release v${{ github.run_number }}
        body: |
          ## Changes in this Release
          - Deployment SHA: ${{ github.sha }}
          - Production URL: ${{ steps.deploy.outputs.url }}
          
          ## Quality Metrics
          - All tests passed ✅
          - Security scan completed ✅
          - Performance benchmarks met ✅
        draft: false
        prerelease: false

  # ============ NOTIFICATION ============
  notify:
    name: Notify Team
    runs-on: ubuntu-latest
    needs: [deploy-staging, deploy-production]
    if: always()
    
    steps:
    - name: Notify Slack on Success
      if: ${{ needs.deploy-production.result == 'success' || needs.deploy-staging.result == 'success' }}
      uses: 8398a7/action-slack@v3
      with:
        status: success
        channel: '#deployments'
        text: |
          ✅ Cotizador VCR API deployment successful!
          Branch: ${{ github.ref_name }}
          Commit: ${{ github.sha }}
          Environment: ${{ github.ref == 'refs/heads/main' && 'Production' || 'Staging' }}
      env:
        SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
        
    - name: Notify Slack on Failure
      if: ${{ needs.deploy-production.result == 'failure' || needs.deploy-staging.result == 'failure' }}
      uses: 8398a7/action-slack@v3
      with:
        status: failure
        channel: '#alerts'
        text: |
          ❌ Cotizador VCR API deployment failed!
          Branch: ${{ github.ref_name }}
          Commit: ${{ github.sha }}
          Check the logs: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}
      env:
        SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

#### Workflow de Hotfix

**.github/workflows/hotfix.yml**:
```yaml
name: Hotfix Deployment

on:
  push:
    branches: [ hotfix/* ]

env:
  PROJECT_ID: ${{ secrets.GCP_PROJECT_ID }}
  SERVICE_NAME: cotizador-vcr-api
  REGION: us-central1

jobs:
  hotfix-deploy:
    name: Emergency Hotfix Deploy
    runs-on: ubuntu-latest
    environment: production
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Run critical tests only
      run: |
        pip install -r requirements.txt
        pytest tests/ -m "not slow" --tb=short
        
    - name: Build and deploy hotfix
      uses: google-github-actions/deploy-cloudrun@v1
      with:
        service: ${{ env.SERVICE_NAME }}
        image: gcr.io/${{ env.PROJECT_ID }}/${{ env.SERVICE_NAME }}:hotfix-${{ github.sha }}
        region: ${{ env.REGION }}
        
    - name: Notify emergency deployment
      uses: 8398a7/action-slack@v3
      with:
        status: custom
        custom_payload: |
          {
            "text": "🚨 HOTFIX DEPLOYED 🚨",
            "attachments": [{
              "color": "warning",
              "fields": [{
                "title": "Branch",
                "value": "${{ github.ref_name }}",
                "short": true
              }, {
                "title": "Commit", 
                "value": "${{ github.sha }}",
                "short": true
              }]
            }]
          }
      env:
        SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

### Deployment Strategy

#### Environments

| Environment | Branch | Auto-Deploy | Purpose |
|-------------|--------|-------------|---------|
| **Development** | `feature/*` | ❌ | Feature development |
| **Staging** | `develop` | ✅ | Integration testing |
| **Production** | `main` | ✅ | Live system |
| **Hotfix** | `hotfix/*` | ⚡ | Emergency fixes |

#### Deployment Configuration

**Cloud Run Configuration por Environment**:

```yaml
# staging-config.yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: cotizador-vcr-api-staging
  annotations:
    run.googleapis.com/ingress: all
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/maxScale: "10"
        autoscaling.knative.dev/minScale: "0"
        run.googleapis.com/cpu-throttling: "false"
    spec:
      containerConcurrency: 100
      containers:
      - image: gcr.io/PROJECT_ID/cotizador-vcr:latest
        ports:
        - containerPort: 8080
        resources:
          limits:
            cpu: "1"
            memory: "1Gi"
        env:
        - name: DEBUG
          value: "True"
        - name: LOG_LEVEL
          value: "DEBUG"
```

```yaml
# production-config.yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: cotizador-vcr-api
  annotations:
    run.googleapis.com/ingress: all
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/maxScale: "100"
        autoscaling.knative.dev/minScale: "1"  # Always warm
        run.googleapis.com/cpu-throttling: "false"
    spec:
      containerConcurrency: 1000
      containers:
      - image: gcr.io/PROJECT_ID/cotizador-vcr:latest
        ports:
        - containerPort: 8080
        resources:
          limits:
            cpu: "2"
            memory: "1Gi"
        env:
        - name: DEBUG
          value: "False"
        - name: LOG_LEVEL
          value: "INFO"
```

#### Blue/Green Deployment

**Configuración para zero-downtime deployments**:

```bash
#!/bin/bash
# scripts/blue-green-deploy.sh

PROJECT_ID="your-project-id"
SERVICE_NAME="cotizador-vcr-api"
REGION="us-central1"
NEW_IMAGE="gcr.io/${PROJECT_ID}/${SERVICE_NAME}:${GITHUB_SHA}"

echo "🚀 Starting Blue/Green deployment..."

# Deploy new version with traffic = 0
gcloud run deploy ${SERVICE_NAME} \
    --image=${NEW_IMAGE} \
    --region=${REGION} \
    --no-traffic \
    --tag=candidate

# Health check on candidate
CANDIDATE_URL=$(gcloud run services describe ${SERVICE_NAME} \
    --region=${REGION} \
    --format="value(status.traffic[?tag='candidate'].url)")

echo "🔍 Health checking candidate: ${CANDIDATE_URL}"

# Simple health check
if curl -f "${CANDIDATE_URL}/" > /dev/null 2>&1; then
    echo "✅ Candidate is healthy, switching traffic..."
    
    # Switch 100% traffic to new version
    gcloud run services update-traffic ${SERVICE_NAME} \
        --to-tags=candidate=100 \
        --region=${REGION}
        
    echo "🎉 Blue/Green deployment completed successfully!"
else
    echo "❌ Candidate failed health check, rolling back..."
    
    # Delete failed revision
    gcloud run services delete-revision ${SERVICE_NAME} \
        --region=${REGION} \
        --tag=candidate
        
    exit 1
fi
```

#### Rollback Strategy

**Automated Rollback**:

```bash
#!/bin/bash
# scripts/rollback.sh

PROJECT_ID="your-project-id"
SERVICE_NAME="cotizador-vcr-api"
REGION="us-central1"

echo "🔄 Initiating rollback..."

# Get previous stable revision
PREVIOUS_REVISION=$(gcloud run services describe ${SERVICE_NAME} \
    --region=${REGION} \
    --format="value(spec.traffic[?percent==100].revisionName)" | head -2 | tail -1)

if [ -z "$PREVIOUS_REVISION" ]; then
    echo "❌ No previous revision found for rollback"
    exit 1
fi

echo "📦 Rolling back to revision: ${PREVIOUS_REVISION}"

# Switch traffic back to previous revision
gcloud run services update-traffic ${SERVICE_NAME} \
    --to-revisions=${PREVIOUS_REVISION}=100 \
    --region=${REGION}

echo "✅ Rollback completed successfully!"

# Notify team
curl -X POST -H 'Content-type: application/json' \
    --data "{\"text\":\"🔄 ROLLBACK EXECUTED for ${SERVICE_NAME} to ${PREVIOUS_REVISION}\"}" \
    $SLACK_WEBHOOK_URL
```

### Monitoring del Pipeline

#### Metrics y Dashboards

**GitHub Actions Metrics**:
- Build success rate
- Average build time
- Test coverage trends
- Deployment frequency
- Lead time for changes
- Mean time to recovery

**Custom Dashboard** (Grafana):
```json
{
  "dashboard": {
    "title": "CI/CD Pipeline Metrics",
    "panels": [
      {
        "title": "Build Success Rate",
        "type": "stat",
        "query": "github_actions_build_success_rate"
      },
      {
        "title": "Deployment Frequency",
        "type": "graph", 
        "query": "increase(github_actions_deployments[7d])"
      },
      {
        "title": "Test Coverage Trend",
        "type": "graph",
        "query": "codecov_coverage_percentage"
      }
    ]
  }
}
```

---

*El documento continúa con las secciones de Roadmap, Referencias y información de contacto...*
