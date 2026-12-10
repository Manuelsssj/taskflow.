# TaskFlow

Aplicación Flutter para organizar actividades académicas y consultar tareas
de una API de práctica.

## Problema y usuario objetivo

Problema: necesito organizar actividades académicas y saber cuáles faltan.

Usuario objetivo: estudiante que planifica entregas semanales.

## Funcionalidades

- Consultar tareas remotas.
- Abrir el detalle de una tarea.
- Crear tareas mediante un formulario con validación.
- Editar el título de una tarea.
- Eliminar tareas después de confirmar.
- Marcar tareas como completadas o pendientes en memoria.
- Buscar por título sin distinguir mayúsculas y minúsculas.
- Filtrar tareas pendientes y limpiar los filtros.
- Mostrar estados de carga, error y lista vacía.
- Reintentar una consulta fallida.
- Guardar localmente el nombre mostrado en Configuración.

## Requisitos

- Flutter SDK instalado y disponible en la terminal.
- Android SDK y un emulador o dispositivo Android para ejecutar en Android.
- Chrome como alternativa para ejecutar la versión web.
- Git para clonar el repositorio.
- Conexión a internet para descargar dependencias y consultar la API.

El proyecto se ha trabajado con Flutter 3.47.8, VS Code y PowerShell en Windows.

En Windows, si Flutter solicita soporte para enlaces simbólicos al instalar
plugins, activa el Modo de desarrollador del sistema.

## Instalación y ejecución

Clonar el repositorio:

```shell
git clone https://github.com/Manuelsssj/taskflow..git taskflow
cd taskflow
flutter pub get
```

Consultar los dispositivos disponibles:

```shell
flutter devices
```

Ejecutar en un dispositivo disponible:

```shell
flutter run
```

Para ejecutar en Chrome con una dirección local fija:

```shell
flutter run -d chrome --web-port=56745
```

En Chrome, el almacenamiento de preferencias depende del origen de la página.
Conserva el mismo protocolo, dirección y puerto al comprobar la persistencia.

## Arquitectura

El proyecto separa la presentación, el estado y el acceso a datos:

```text
View → ViewModel → Repository → TaskApiService → API
```

- View: presenta los datos y recibe las acciones del usuario.
- ViewModel: administra el estado y coordina las operaciones.
- Repository: ofrece las operaciones sobre las tareas.
- TaskApiService: realiza las peticiones HTTP mediante Dio.
- API: JSONPlaceholder proporciona los datos de práctica.

Provider conecta el ViewModel con las pantallas.
GoRouter administra la navegación.

### Archivos principales

| Archivo o carpeta | Responsabilidad |
|---|---|
| `lib/main.dart` | Inicializa el repositorio y el proveedor del ViewModel. |
| `lib/app/taskflow_app.dart` | Configura la aplicación y sus rutas. |
| `lib/core/app_theme.dart` | Define el tema visual. |
| `lib/core/task_failure.dart` | Representa errores con mensajes para el usuario. |
| `lib/core/user_preferences.dart` | Lee y guarda el nombre localmente. |
| `lib/core/settings_screen.dart` | Permite consultar y cambiar el nombre. |
| `lib/features/tasks/domain/task.dart` | Define el modelo Task. |
| `lib/features/tasks/data/` | Contiene el contrato del repositorio, sus implementaciones y el servicio HTTP. |
| `lib/features/tasks/presentation/` | Contiene las pantallas, los controles de búsqueda y TasksViewModel. |
| `test/` | Contiene pruebas y un repositorio falso para ejecutarlas sin consultar la API. |

### Rutas de la aplicación

| Ruta | Pantalla |
|---|---|
| `/` | Lista de tareas. |
| `/task/:id` | Detalle de la tarea seleccionada. |
| `/new` | Formulario de creación. |
| `/settings` | Configuración del nombre. |

El detalle utiliza el identificador para buscar la tarea cargada en el
ViewModel. Un identificador inexistente muestra un mensaje.

## Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.

2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.

3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario valida los datos y la tarea aparece en la lista
   después de recibir una respuesta satisfactoria.

4. Como estudiante, quiero editar una tarea para corregir su título.
   Criterio: el cambio aparece en lista y detalle después de recibir
   una respuesta satisfactoria.

5. Como estudiante, quiero eliminar una tarea para limpiar la lista.
   Criterio: después de confirmar y recibir una respuesta satisfactoria,
   la tarea desaparece de la lista.

Las escrituras de esta práctica son simuladas por JSONPlaceholder
y no se conservan en el servidor.

## Modelo de datos

| Propiedad | Tipo | Significado |
|---|---|---|
| id | int | Identificador de la tarea. |
| title | String | Título de la tarea. |
| description | String | Descripción de la tarea. |
| priority | String | Prioridad local o valor predeterminado para tareas de la API. |
| isCompleted | bool | Indica si la tarea está completada. |
| userId | int | Identificador del usuario de prueba. |

Task.fromJson convierte los datos JSON en un objeto Task y reconoce
completed como estado de finalización.

El repositorio local conserva las cinco tareas académicas de las primeras
sesiones como datos de ejemplo. La aplicación utiliza actualmente el
repositorio remoto.

## API y limitaciones

TaskFlow utiliza JSONPlaceholder mediante Dio.

URL base:

```text
https://jsonplaceholder.typicode.com
```

Consulta utilizada:

```text
https://jsonplaceholder.typicode.com/todos?userId=2
```

El usuario de prueba está definido en TaskApiService mediante userId=2.
Este identificador no representa una sesión autenticada.

### Operaciones

| Método | Ruta | Operación |
|---|---|---|
| GET | `/todos?userId=2` | Consultar las tareas del usuario de prueba. |
| POST | `/todos` | Simular la creación de una tarea. |
| PATCH | `/todos/{id}` | Simular la actualización del título. |
| DELETE | `/todos/{id}` | Simular la eliminación de una tarea. |

### Campos recibidos

La API entrega userId, id, title y completed.
Task.fromJson convierte completed en isCompleted.

La API no entrega description ni priority. La aplicación utiliza:

- description: "Sin descripción (API)".
- priority: "Sin prioridad (API)".

Estos valores los agrega TaskFlow y no proceden del servidor.

### Limitaciones conocidas

- JSONPlaceholder simula las escrituras y no conserva los cambios.
- Actualizar o reiniciar vuelve a consultar los datos originales.
- La descripción y la prioridad de las tareas creadas se mantienen
  en memoria y no se envían a JSONPlaceholder.
- Marcar una tarea como completada o pendiente modifica la copia en memoria,
  sin enviar esa actualización al servidor.
- El formulario permite seleccionar una fecha, pero actualmente no se
  almacena como propiedad del modelo Task ni se envía a la API.
- Las consultas y escrituras remotas requieren conexión a internet.

## Estados de la lista

- Carga: indicador y mensaje "Cargando tus tareas...".
  El botón superior de actualización permanece deshabilitado.
- Éxito: tareas remotas y acceso al detalle.
- Vacío: "No hay tareas para el usuario seleccionado."
  y botón Actualizar.
- Error: mensaje comprensible y botón Reintentar.

### Cómo comprobarlos

1. Éxito: cargar con internet y abrir una tarea.
2. Error: desconectar internet y pulsar Actualizar tareas.
3. Reintento: recuperar internet y pulsar Reintentar.
4. Vacío: cambiar temporalmente userId a 9999 y reiniciar.
5. Carga: actualizar y observar el indicador. Si es necesario,
   limitar temporalmente la red desde las herramientas de Chrome.

Al finalizar, restaurar userId=2 y quitar la limitación de red.

## Búsqueda y filtros

La búsqueda compara el título sin distinguir mayúsculas y minúsculas.
Solo pendientes puede combinarse con el texto del buscador.

Los filtros calculan una lista derivada y no eliminan tareas del repositorio
ni realizan una nueva consulta a la API.

Si no hay coincidencias, aparece "No hay resultados para estos filtros.".

Limpiar filtros vacía el buscador, desactiva Solo pendientes y recupera
todas las tareas cargadas.

## Preferencia de usuario

TaskFlow guarda el nombre desde Configuración mediante shared_preferences
y su API SharedPreferencesAsync.

La clave utilizada es user_name. Si no hay un nombre guardado, muestra
"Estudiante".

Esta preferencia es local y no representa una sesión autenticada.
No se almacenan contraseñas ni tokens.

## Accesibilidad

Los botones de actualizar y configuración tienen tooltip.
El estado de las tareas se representa con iconos y con texto en el detalle,
sin depender únicamente del color.

Se comprobó el funcionamiento con texto grande en el emulador Android
durante la sesión 14.

## Pruebas

Ejecutar desde la raíz del proyecto:

```shell
dart format lib test
flutter analyze
flutter test
```

Las seis pruebas actuales comprueban:

- Conversión de JSON y valores predeterminados del modelo.
- Estado vacío del ViewModel.
- Manejo de una carga fallida en el ViewModel.
- Validación del título obligatorio del formulario.
- Presentación del estado vacío en la lista.
- Presentación del error y disponibilidad del reintento.

Las pruebas utilizan un repositorio falso y no requieren consultar
JSONPlaceholder.

## Capturas

### Lista de tareas

![Lista de tareas](docs/capturas/lista.png)

### Detalle de una tarea

![Detalle de una tarea](docs/capturas/detalle.png)

### Formulario

![Formulario de creación de tareas](docs/capturas/formulario.png)

### Manejo de errores

![Mensaje de error y botón Reintentar](docs/capturas/error.png)