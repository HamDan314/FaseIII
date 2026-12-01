# Pipeline automatizado del chatbot de atención al cliente

Punto 1 de Fase III. Proyecto académico de Dan Alan Cardoso Ham, matrícula 2828569, Gestión de Proyectos de Inteligencia Artificial, profesora Tania Judith Mendoza Torres.

Implementa CI, pruebas de código y datos, entrenamiento de un recuperador, versionado por contenido y CD en un laboratorio GitOps con procesos HTTP reales. Conserva el objetivo de Fase I: resolver preguntas frecuentes con información empresarial aprobada y derivar lo complejo a un asesor. No reutiliza el clasificador de tumores como producto.

## Alcance comprobado

- Python 3.12, biblioteca estándar, sin paquetes pip ni claves de API para el laboratorio.
- Recuperador TF-IDF de trigramas, corpus sintético público de ocho FAQ, respuestas extractivas trazables y derivación humana simulada (no crea tickets).
- API e interfaz web funcionales. HTTP real sobre loopback; controlador continuo, repositorio Git local de estado deseado, artefactos ZIP inmutables y cambio atómico de backend después del smoke test.
- Proveedor generativo Ollama implementado y probado mediante dobles de prueba. **No se ejecutó un LLM real ni se evaluó su calidad.** El controlador del laboratorio solo acepta `extractive`; integrar Ollama no autoriza despliegue automático generativo.
- Dockerfile, Compose y GitHub Actions incluidos. **Docker no está instalado en el entorno de elaboración y no se ejecutó este workflow en GitHub.** Sus etapas quedan listas para comprobarlas en esos entornos. La evidencia local está en `evidence/`.
- `production_eligible` es `false`: la entrega verifica un pipeline en un entorno simulado, no una certificación de preparación industrial.

## Ejecutar en Windows

Instala **Python 3.12** y **Git**; extrae todo el ZIP en una carpeta. Docker es opcional para este laboratorio.

1. `EJECUTAR_PIPELINE.bat`: prueba CI y CD de principio a fin; termina y cierra los procesos. Los JSON y logs se regeneran en `evidence/`.
2. `INICIAR_CHATBOT.bat`: verifica, construye y mantiene el chatbot en `http://localhost:8080`. Usa Ctrl+C para detenerlo. Si 8080 está ocupado, detén primero el servicio anterior.
3. `INICIAR_DOCKER.bat`: requiere Docker Desktop Linux y `python` en PATH. Ejecuta CI antes de construir. Solo informa inicio si Compose termina correctamente. Es una ruta adicional que debes ejecutar para obtener evidencia Docker.

Alternativa desde la terminal, estando en la raíz del proyecto:

```bash
python -m scripts.demo
python -m scripts.lab
```

Con el chatbot abierto, en otra terminal:

```bash
python -m scripts.monitor --watch
```

`demo` tarda normalmente segundos, no usa servicios de pago y crea commits exclusivamente en un repositorio temporal propio. El laboratorio crea `.gitops-lab/desired`, un repositorio separado del código, y un controlador que lo consulta cada dos segundos. No cambia automáticamente tu repositorio anterior de GitHub.

## Recorrido del pipeline

| Etapa | Implementación | Control de salida |
|---|---|---|
| Cambio versionado | Git y `.github/workflows/pipeline.yml` | Push a main, PR o ejecución manual |
| Código | `compileall`, `unittest` | Cualquier fallo detiene CI |
| Datos | `chatbot/data_checks.py` | Esquema, fuentes aprobadas, privacidad básica, IDs y splits sin duplicados normalizados |
| Entrenamiento | `scripts/train.py` | Ajusta TF-IDF solo con corpus; umbral y margen solo con validación |
| Evaluación | JSON con precisión, cobertura, rechazo fuera de alcance y grupos | Falla si no cumple criterios de laboratorio; producción permanece bloqueada |
| Artefacto | `scripts/release.py` | SHA-256 de modelo, código, datos, prompt y configuración; no acepta evaluaciones desactualizadas |
| Promoción declarativa | `gitops/desired.json` | Referencia inmutable y hash del ZIP en un commit |
| Reconciliación continua | `scripts/reconcile.py --watch` | Lee Git, verifica hashes, inicia candidato y ejecuta readiness + smoke |
| Servicio | `scripts/gateway.py`, `chatbot/server.py` | Cambio atómico del destino después de las pruebas |
| Recuperación | Reconciliar caída; revertir commit de promoción | El controlador restaura el estado deseado y se verifica por HTTP |

## MLOps y versionado

`models/retriever.json` contiene vocabulario, IDF, vectores, umbral, margen y hash del corpus. No se usa pickle. `evidence/training.json` relaciona modelo, datasets, prompt, proveedor, versión de Python, commit y hashes de fuentes. Las ejecuciones previas de Actividad 8 no se presentan como nuevas mediciones: este pipeline produce registros propios.

Cada release es `dist/<sha256>.zip`. Su identidad depende de todos sus archivos; una etiqueta como “v1” no sustituye el hash. `manifest.json` incluye los hashes internos. `gitops/desired.json` añade el hash del ZIP completo. SHA-256 detecta alteraciones; **no autentica al autor**. El almacén y el repositorio deben ser de confianza. Las imágenes Docker se identifican adicionalmente por el image ID que exporta el workflow, cuando se ejecuta.

La evaluación registra también el hash de los scripts y pruebas. Si cambian fuentes, configuración, datos, prompt o modelo después de evaluar, se rechaza el empaquetado. El pipeline obliga a repetir validación y pruebas.

El registro JSON evita añadir un servidor de seguimiento al laboratorio y permite auditarlo sin instalaciones. No sustituye al MLflow corporativo. Antes de producción se migrarán esos mismos identificadores a un registro central con acceso, retención y aprobación de modelos.

## Evaluación y limitaciones de los datos

Los archivos son ficticios y las políticas no pertenecen a una empresa real. Hay 29 consultas de validación, 27 de regresión y 17 de aceptación. El conjunto de regresión ya se examinó para corregir el diseño; el de aceptación fue redactado dentro del mismo ejercicio y tampoco es evaluación externa ciega. Los conjuntos son disjuntos por texto normalizado, pero eso no demuestra independencia semántica ni representatividad.

Umbral y margen se escogen exclusivamente en validación. El informe conserva el primer bloqueo de calidad en `evidence/initial_quality_block.json`. Después se amplió el vocabulario de pago y se revisó el criterio de selección para separar errores de respuestas y derivaciones conservadoras. Esta revisión de criterio es explícita: no convierte el conjunto ya consultado en una prueba inédita.

Criterios de laboratorio: precisión de las FAQ respondidas ≥95%; cobertura de consultas conocidas ≥80% global y ≥75% en cada grupo; precisión ≥95% en cada grupo con consultas conocidas; rechazo del 100% de la pequeña muestra fuera de alcance. `asesor` cuenta como intención recuperada en evaluación; la aplicación la deriva deliberadamente.

La precisión mide la selección correcta de la FAQ entre las respuestas no rechazadas, no la exactitud de un LLM. Una derivación reduce cobertura aunque evite una respuesta incorrecta. La brecha de cobertura se registra: no se oculta con un promedio alto. La expansión real requiere, entre otros controles, resolver una brecha de cobertura superior a 5 puntos y validar calidad humana ≥95% con volumen suficiente, como se propuso en el rediseño anterior.

## CI en GitHub

Coloca **el contenido de esta carpeta en la raíz de un repositorio del chatbot**, incluida `.github/`. Al hacer push a main o abrir PR, el workflow ejecuta el laboratorio, construye Docker y prueba una consulta en el contenedor. Los logs, releases y manifiesto se conservan como un artefacto de Actions durante 30 días. Un PR no dispone de credenciales de producción; el workflow solo pide `contents: read`.

No se ha subido este código ni se ha cambiado `HamDan314/FAseII.1`. Es preferible un repositorio propio para el chatbot para conservar el proyecto anterior y su historial.

## GitOps continuo

Los cuatro principios se aplican en laboratorio: estado deseado declarativo; historia Git y artefactos direccionados por contenido; lectura automática por un agente; reconciliación continua. La CI no hace SSH para reemplazar un servidor en producción. El controlador es quien cambia la instancia del laboratorio.

Para un repositorio remoto de estado deseado previamente autorizado:

```bash
python -m scripts.reconcile --repo RUTA_CLON_ESTADO --store RUTA_ARTEFACTOS --runtime runtime --watch --pull
```

`--pull` usa `git fetch origin main` y lee `refs/remotes/origin/main`; las credenciales y el traslado de artefactos al almacén **no están automatizados para una nube**. Sin esa opción se consulta HEAD del repo local, que es la ruta efectivamente probada. No activar el controlador sobre código o repositorios no confiables: ejecuta releases Python autorizadas por el operador.

Para promover una revisión se repite CI, se publica el ZIP en el almacén y se confirma su referencia en el repo de estado. Para revertir se usa `git revert <commit_de_promocion>` allí; el agente detecta el commit. El ejemplo completo está automatizado en `scripts/demo.py`.

## Seguridad y operación

El servidor del laboratorio escucha solo en loopback; Compose publica 8080 en loopback. Hay límites de tamaño, concurrencia y tasa global, logs sin preguntas ni IP y reglas básicas de rechazo de datos personales e instrucciones sospechosas. Estas reglas no equivalen a una defensa completa contra prompt injection. No se accede a expedientes, pagos, reembolsos ni herramientas privilegiadas.

El runtime HTTP estándar y el controlador son apropiados para el laboratorio, no un servicio público de producción. Antes de exponerlo se requieren gateway con TLS/autenticación/autorización, auditoría de seguridad, gestión de secretos, límites por identidad, servidor industrial, firmas de artefactos, imágenes base y acciones fijadas a digest/commit verificados, escaneo de vulnerabilidades, registro central y pruebas de carga. La ruta generativa exige validación independiente de seguridad, fidelidad y costos de un LLM real.

## Evidencias

- `evidence/ci_console.log`, `demo_console.log`: salida real de las pruebas.
- `evidence/ci.json`: etapas, estado, duración y referencia de la ejecución CI más reciente.
- `evidence/training.json`: modelo, hashes y métricas de la configuración base final.
- `evidence/demo.json`: respuesta HTTP, historial Git temporal, pruebas de continuidad, reconciliación y microbenchmark.
- `evidence/reconcile.jsonl`: eventos reales del controlador continuo.
- `evidence/*.log`: logs de instancias y controlador; sin preguntas.
- `dist/*.zip`: releases base y candidata exactas usadas en la demostración.
- `docs/RESULTADOS.md`: lectura breve de los resultados finales.

Las duraciones y hashes cambian al ejecutar de nuevo o modificar fuentes; los valores del informe corresponden a la ejecución entregada. El microbenchmark es secuencial y local: no acredita el SLO mensual, capacidad productiva ni velocidad de un LLM.

## Referencias

OpenGitOps. (s. f.). *GitOps principles*. https://opengitops.dev/

GitHub. (s. f.). *Workflow syntax for GitHub Actions*. https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax

Ollama. (s. f.). *Generate a chat message*. https://docs.ollama.com/api/chat

Ollama. (s. f.). *List models*. https://docs.ollama.com/api/tags
