# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio: https://github.com/Manuelsssj/taskflow..git.
- APK: se entrega por separado el archivo app-release.apk, generado en
  build/app/outputs/flutter-apk/app-release.apk.
- Problema que resuelve: TaskFlow permite consultar y organizar tareas
  académicas. Facilita identificar actividades pendientes, revisar sus
  detalles y buscar tareas por título o estado.
- Usuario objetivo: estudiante que organiza sus actividades y entregas.
- Historial: el repositorio contiene al menos 16 commits del curso.
  Antes de esta entrega se verificaron 17 commits en origin/main.

## 2. Resultado de la aplicación

### Listado remoto de tareas

![Listado remoto de tareas](capturas/lista.png)

La lista presenta las tareas consultadas en la API, con título,
prioridad y un icono que representa su estado.

### Detalle de una tarea

![Detalle de una tarea](capturas/detalle.png)

Al seleccionar una tarjeta, se muestra la información de esa tarea
y las acciones disponibles.

### Formulario

![Formulario de creación de tareas](capturas/formulario.png)

El formulario permite ingresar los datos de una tarea y valida
el título antes de enviarla.

### Error recuperable

![Error recuperable y Reintentar](capturas/error.png)

Cuando falla la consulta, la aplicación muestra un mensaje
y permite volver a intentarlo mediante Reintentar.

## 3. Cómo funciona

### Arquitectura

View → ViewModel → Repository → TaskApiService → API.

Las pantallas presentan la información. TasksViewModel administra
el estado y coordina las operaciones mediante el repositorio.
TaskApiService realiza las peticiones HTTP con Dio.

Provider actualiza las pantallas cuando cambia el estado.
GoRouter permite navegar entre lista, detalle, formulario y configuración.

### API utilizada

URL base: https://jsonplaceholder.typicode.com

- GET /todos?userId=2: consultar tareas del usuario de prueba.
- POST /todos: simular la creación de una tarea.
- PATCH /todos/{id}: simular la actualización del título.
- DELETE /todos/{id}: simular la eliminación.

La respuesta de consulta contiene userId, id, title y completed.
La aplicación convierte completed en isCompleted.

Como la API no proporciona descripción ni prioridad, TaskFlow utiliza
"Sin descripción (API)" y "Sin prioridad (API)" como valores iniciales.

### Flujo comprobado

Se instaló el APK release en el emulador Android y se abrió desde
el lanzador del sistema.

Se comprobó la carga del listado, la apertura del detalle,
la validación del título vacío y la creación de una tarea válida.
También se comprobó la aparición del error sin conexión y la recuperación
del listado al restablecer internet y pulsar Reintentar.

### Pruebas y compilación

- flutter analyze: sin problemas.
- flutter test: las seis pruebas finalizaron correctamente.
- flutter build apk --release: APK generado correctamente.
- flutter install --release: instalación correcta en el emulador Android.

### Limitaciones conocidas

JSONPlaceholder simula las escrituras y no guarda los cambios
permanentemente. Al actualizar o reiniciar la aplicación, se recuperan
los datos originales del servidor.

La descripción y la prioridad de tareas creadas se mantienen en memoria.
El cambio de completada o pendiente también es local.

La consulta remota requiere internet. El nombre de Configuración se guarda
como una preferencia local y no representa una sesión autenticada.