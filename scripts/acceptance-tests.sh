
#!/usr/bin/env bash

set -euo pipefail

BASE_URL="${1:-http://localhost:9004}"
BASE_URL="${BASE_URL%/}"
API_URL="$BASE_URL/api/v1/vehiculos"

RESPUESTA=$(mktemp)

trap 'rm -f "$RESPUESTA"' EXIT

APROBADAS=0

echo "========================================"
echo " PRUEBAS DE ACEPTACION - MS VEHICULOS"
echo "========================================"
echo "URL: $BASE_URL"

# Funcion para realizar solicitudes HTTP
solicitud() {
    local metodo="$1"
    local url="$2"
    local esperado="$3"

    shift 3

    local codigo

    codigo=$(curl -sS \
        --max-time 30 \
        -o "$RESPUESTA" \
        -w "%{http_code}" \
        -X "$metodo" \
        "$url" \
        "$@")

    case " $esperado " in
        *" $codigo "*)
            echo "HTTP $codigo - Correcto"
            ;;
        *)
            echo "ERROR: Se esperaba HTTP $esperado"
            echo "HTTP recibido: $codigo"
            cat "$RESPUESTA"
            echo
            exit 1
            ;;
    esac
}

# Registrar una prueba exitosa
aprobar() {
    APROBADAS=$((APROBADAS + 1))
    echo "RESULTADO: PASS"
    echo "----------------------------------------"
}

# Esperar que Spring Boot este disponible
echo "Esperando disponibilidad del microservicio..."

DISPONIBLE=false

for i in $(seq 1 60); do
    if curl -fsS --max-time 5 \
        "$BASE_URL/actuator/health" 2>/dev/null |
        jq -e '.status == "UP"' > /dev/null; then

        DISPONIBLE=true
        break
    fi

    echo "Intento $i de 60"
    sleep 5
done

if [ "$DISPONIBLE" != "true" ]; then
    echo "ERROR: El microservicio no esta disponible"
    exit 1
fi

# PA01: Health check
echo "PA01 - Comprobar estado de salud"

solicitud GET "$BASE_URL/actuator/health" "200"

jq -e '.status == "UP"' \
    "$RESPUESTA" > /dev/null

aprobar

# PA02: Documentacion OpenAPI
echo "PA02 - Comprobar documentacion OpenAPI"

solicitud GET "$BASE_URL/v3/api-docs" "200"

jq -e '.paths | type == "object"' \
    "$RESPUESTA" > /dev/null

aprobar

# PA03: Listar vehiculos
echo "PA03 - Listar vehiculos"

solicitud GET "$API_URL" "200"

jq -e 'type == "array"' \
    "$RESPUESTA" > /dev/null

aprobar

# PA04: Vehiculo inexistente
echo "PA04 - Consultar vehiculo inexistente"

solicitud GET "$API_URL/99999999" "404"

aprobar

# Datos para las pruebas
VEHICULO='{
    "patente": "ABCD12",
    "marca": "Toyota",
    "modelo": "Yaris",
    "anio": 2020,
    "color": "Rojo",
    "tipo": "Sedan",
    "disponible": true
}'

# PA05: Crear vehiculo
echo "PA05 - Crear vehiculo"

solicitud POST "$API_URL" "200 201" \
    -H "Content-Type: application/json" \
    -d "$VEHICULO"

ID=$(jq -er '.id | select(type == "number" and . > 0)' \
    "$RESPUESTA")

jq -e '.patente == "ABCD12"' \
    "$RESPUESTA" > /dev/null

echo "Vehiculo creado con ID: $ID"

aprobar

# PA06: Consultar vehiculo creado
echo "PA06 - Consultar vehiculo creado"

solicitud GET "$API_URL/$ID" "200"

jq -e --argjson id "$ID" \
    '.id == $id and
     .patente == "ABCD12" and
     .marca == "Toyota" and
     .modelo == "Yaris"' \
    "$RESPUESTA" > /dev/null

aprobar

# PA07: Patente duplicada
echo "PA07 - Validar patente duplicada"

solicitud POST "$API_URL" "409" \
    -H "Content-Type: application/json" \
    -d "$VEHICULO"

aprobar

# PA08: Eliminar vehiculo
echo "PA08 - Eliminar vehiculo de prueba"

solicitud DELETE "$API_URL/$ID" "200 204"

aprobar

# PA09: Verificar eliminacion
echo "PA09 - Consultar vehiculo eliminado"

solicitud GET "$API_URL/$ID" "404"

aprobar

echo "========================================"
echo " RESULTADOS FINALES"
echo "========================================"
echo "Pruebas ejecutadas: 9"
echo "Pruebas aprobadas: $APROBADAS"
echo "Pruebas fallidas: $((9 - APROBADAS))"
echo "ESTADO FINAL: SUCCESS"
