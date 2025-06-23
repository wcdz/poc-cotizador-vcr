from fastapi import APIRouter, HTTPException, Depends, Request
from typing import Dict, Any
import json
from src.services.cotizacion import CotizadorService
from src.models.schemas.cotizacion_schema import CotizacionInput, ParametrosRumbo, ParametrosEndosos
from src.common.tipo_producto import TipoProducto

router = APIRouter()


def get_coleccion_cotizacion():
    return CotizadorService()


@router.post("/coleccion-cotizacion")
async def get_coleccion_cotizacion(
    request: Request,
    service: CotizadorService = Depends(get_coleccion_cotizacion),
):
    """
    🚀 ENDPOINT REFACTORIZADO SIGUIENDO EL PATRÓN STRATEGY
    
    Obtiene una colección de cotizaciones para diferentes períodos.
    Soporta tanto el formato directo como el formato del API Gateway.
    
    Formatos soportados:
    1. Formato directo:
       {
           "producto": "RUMBO",
           "parametros": {
               "edad_actuarial": 18,
               "sexo": "M",
               "prima": 300
           }
       }
    
    2. Formato API Gateway:
       {
           "api_id": "gateway_id",
           "body": {
               "producto": "RUMBO",
               "parametros": {
                   "edad_actuarial": 18,
                   "sexo": "M",
                   "prima": 300
               }
           },
           "product": "RUMBO"
       }
    
    Args:
        request: Request HTTP con los datos de cotización
        service: Servicio de cotización inyectado
        
    Returns:
        Colección de cotizaciones según el producto especificado
    """
    try:
        # Obtener el body como JSON
        body_data = await request.json()
        
        # Determinar el formato y extraer los datos
        cotizacion_data = None
        
        if "body" in body_data and isinstance(body_data["body"], dict):
            # Formato Gateway - extraer datos del campo 'body'
            print(f"[DEBUG] Formato Gateway detectado: {body_data}")
            cotizacion_data = body_data["body"]
        elif "producto" in body_data and "parametros" in body_data:
            # Formato directo
            print(f"[DEBUG] Formato directo detectado: {body_data}")
            cotizacion_data = body_data
        else:
            raise ValueError("Formato no válido. Debe incluir 'producto' y 'parametros' directamente o dentro del campo 'body'")
        
        # Validar que los campos requeridos estén presentes
        if "producto" not in cotizacion_data or "parametros" not in cotizacion_data:
            raise ValueError("Faltan campos requeridos: 'producto' y 'parametros'")
        
        # Validar y crear el producto
        try:
            producto = TipoProducto(cotizacion_data["producto"])
        except ValueError:
            raise ValueError(f"Producto '{cotizacion_data['producto']}' no es válido")
        
        # Crear los parámetros según el tipo de producto
        parametros_data = cotizacion_data["parametros"]
        
        if producto == TipoProducto.RUMBO:
            parametros = ParametrosRumbo(**parametros_data)
        elif producto == TipoProducto.ENDOSOS:
            parametros = ParametrosEndosos(**parametros_data)
        else:
            raise ValueError(f"Tipo de producto '{producto}' no soportado")
        
        # Crear el objeto CotizacionInput
        cotizacion = CotizacionInput(producto=producto, parametros=parametros)
        
        # Validar los parámetros del producto
        cotizacion.validate_product_parameters()
        
        return service.get_coleccion_cotizacion(cotizacion)
    except json.JSONDecodeError:
        raise HTTPException(status_code=400, detail="Formato JSON inválido")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error al procesar la cotización: {str(e)}"
        )
