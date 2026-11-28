---
id: F-12
titulo: Registro de cajero
version: 0.1.0
fecha: 2026-11-28
estado: borrador
autores: [Jeanfer Rivera, Santiago Samboni, Miguel Ángel Blanco, Luis Miguel Delgado, Santiago Sierra]
requisitos: [RF-29]
depende_de: [F-01]
---

# F-12 · Registro de cajero

## Objetivo

Una persona que trabaja en una tienda crea su cuenta de cajero y queda asociada a esa tienda.

## Historia de usuario

**Como** cajero nuevo de una tienda de NevaraFresh, **quiero** crear mi cuenta con mi correo y una contraseña, **para** poder registrar ventas en mi tienda.

## Flujo principal

1. En el inicio de sesión, la persona elige "Crear cuenta".
2. El sistema muestra el formulario de registro con nombre completo, correo, contraseña, confirmación de contraseña y la lista de tiendas.
3. La persona llena los datos, elige su tienda y elige "Registrarme".
4. El sistema crea la cuenta en Supabase Auth y su fila en la tabla `usuario` con rol `cajero`, la tienda elegida y `activo` en verdadero.
5. El sistema inicia la sesión y abre el punto de venta de su tienda.

## Flujos alternos

- **A1 · Volver al inicio de sesión:** la persona elige "Ya tengo cuenta" y el sistema vuelve al inicio de sesión sin crear nada.

## Reglas

- Todos los campos son obligatorios.
- El correo debe tener formato válido y no puede estar registrado.
- La contraseña tiene al menos 6 caracteres y la confirmación debe coincidir.
- Toda cuenta creada desde la app es de rol `cajero`. Las cuentas de administrador no se crean desde la app; se crean de antemano en Supabase.
- La lista de tiendas se lee de la tabla `tienda`.

## Estados

- **Cargando:** mientras se cargan las tiendas, la lista muestra que está cargando. Mientras se crea la cuenta, "Registrarme" muestra que está en proceso y no se puede volver a elegir.
- **Vacío:** si falta un campo, el sistema lo señala en el campo que falta.
- **Error:** si el correo ya existe, la persona ve "Ese correo ya está registrado". Si no hay conexión, ve "No hay conexión con el servidor. Intenta de nuevo." En ambos casos sigue en el formulario con sus datos.

## Datos

- Nombre completo, correo, contraseña y tienda. Se guardan en Supabase Auth (correo y contraseña) y en la tabla `usuario` (id de Auth, nombre, correo, rol, tienda, activo).

## Criterios de aceptación

```gherkin
Escenario: CA-1
  Dado el formulario de registro con todos los datos válidos y la tienda "Sede Norte"
  Cuando la persona elige "Registrarme"
  Entonces se crea su cuenta de cajero de "Sede Norte" y entra al punto de venta de esa tienda

Escenario: CA-2
  Dada una cuenta recién registrada
  Cuando la persona cierra la app, la vuelve a abrir e inicia sesión con ese correo
  Entonces entra como cajero de la tienda que eligió

Escenario: CA-3
  Dado un correo que ya está registrado
  Cuando la persona intenta registrarse con él
  Entonces ve "Ese correo ya está registrado" y no se crea otra cuenta

Escenario: CA-4
  Dada una confirmación de contraseña distinta a la contraseña
  Cuando la persona elige "Registrarme"
  Entonces el sistema lo señala en el campo de confirmación y no crea la cuenta

Escenario: CA-5
  Dado el formulario de registro
  Cuando la persona lo revisa
  Entonces no hay ninguna opción para elegir el rol de administrador
```

## Fuera de alcance

- Crear cuentas de administrador.
- Confirmar el correo con un enlace.
- Que un administrador apruebe las cuentas nuevas.

## Preguntas abiertas

- Ninguna.

## Historial

- 0.1.0 · 2026-11-28 · Primera versión.