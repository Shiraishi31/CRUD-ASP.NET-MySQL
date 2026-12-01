# CRUD ASP.NET Web Forms + MySQL

CRUD de usuarios hecho con **ASP.NET Web Forms (.NET Framework)**, **página maestra con Bootstrap 5** y **MySQL con procedimientos almacenados**.

## Estructura

```
CRUD/
├── MP.Master                     Página maestra (navbar de Bootstrap + ContentPlaceHolder)
├── Pages/
│   ├── Index.aspx(.cs)           Listado (GridView) con Read / Update / Delete
│   └── CRUD.aspx(.cs)            Formulario: Crear, Consultar, Modificar, Eliminar
├── Web.config                    Cadena de conexión "conexion"
├── creacion_crud_html.sql        Crea la BD, la tabla, los procedimientos y registros de prueba
└── actualizar_bd_existente.sql   Actualiza una BD que ya existía sin borrar datos
```

## Base de datos (`crudasp`)

Tabla `usuarios`: `idUsuario`, `Nombre`, `Edad`, `Correo` (único), `FechaNacimiento`
y los **campos de auditoría**:

| Campo | Para qué sirve |
|---|---|
| `FechaDeInsercion` | Fecha y hora en que se creó el registro (`DEFAULT CURRENT_TIMESTAMP`) |
| `FechaModificacion` | Se actualiza sola en cada `UPDATE` (`ON UPDATE CURRENT_TIMESTAMP`) |
| `Anulado` | `1` = activo, `0` = eliminado |
| `FechaEliminacion` | Fecha y hora de la eliminación lógica |

Procedimientos almacenados:

| Procedimiento | Uso |
|---|---|
| `sp_load()` | Lista los usuarios activos (`Anulado = 1`) para el GridView |
| `sp_read(_idUsuario)` | Trae un usuario para Consultar / Modificar / Eliminar |
| `insert_user(_nombre, _correo, _edad, _fechanacimiento)` | Crea un usuario |
| `sp_update(_idUsuario, _nombre, _correo, _edad, _fechanacimiento)` | Modifica un usuario |
| `sp_delete(_idUsuario)` | **Eliminación lógica**: `Anulado = 0` y `FechaEliminacion = NOW()` |

## Cómo ejecutarlo

1. En MySQL Workbench o phpMyAdmin ejecuta `creacion_crud_html.sql`
   (o `actualizar_bd_existente.sql` si ya tenías la tabla y quieres conservar los datos).
2. En `Web.config`, coloca tu usuario y contraseña de MySQL en la cadena `conexion`:
   ```xml
   <add name="conexion" connectionString="Server=localhost;Database=crudasp;Uid=root;Pwd=TU_PASSWORD;" providerName="MySql.Data.MySqlClient" />
   ```
3. Abre `CRUD.slnx` en Visual Studio. Si faltan paquetes, clic derecho en la solución → **Restaurar paquetes NuGet** (usa `MySql.Data`).
4. **Compilar → Recompilar solución** y ejecuta. Abre `Pages/Index.aspx`.

## Funcionamiento

- **Index.aspx** muestra los usuarios activos. Cada fila tiene:
  - **Read** → `CRUD.aspx?id=X&op=R` (datos de solo lectura)
  - **Update** → `CRUD.aspx?id=X&op=U`
  - **Delete** → elimina ahí mismo en el Index con `sp_delete` y refresca la tabla
- **CRUD.aspx** lee `id` y `op` con `Request.QueryString` y activa el botón que corresponde
  (`C` Crear, `R` Consultar, `U` Modificar, `D` Eliminar).
