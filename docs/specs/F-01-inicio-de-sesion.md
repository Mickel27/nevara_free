---
id: F-01
titulo: Inicio de sesión
version: 0.3.1
fecha: 2026-11-30
estado: borrador
autores: [Jeanfer Rivera, Santiago Samboni, Miguel Ángel Blanco, Luis Miguel Delgado, Santiago Sierra]
requisitos: [RF-25, RF-26, RF-27, RF-28, RF-33]
depende_de: []
---

# F-01 · Inicio de sesión

## Objetivo

El cajero y el administrador entran a la app con su cuenta y ven solo las opciones de su rol.

## Historia de usuario

**Como** usuario de NevaraFresh (cajero o administrador), **quiero** iniciar sesión con mi cuenta, **para** acceder solo a las opciones de mi rol.

## Flujo principal

1. El usuario escribe su correo y su contraseña.
2. El usuario elige "Iniciar sesión".
3. El sistema valida la cuenta y lee el rol del usuario.
4. Si es administrador, el sistema abre el resumen de la cadena con el menú Dashboard, Inventario e Historial de ventas.
5. Si es cajero, el sistema abre el punto de venta de su tienda con el menú Punto de venta, Stock de mi tienda y Mis ventas.

## Flujos alternos

- **A1 · Acceso de demostración:** el usuario elige "Demo administrador" o "Demo cajero" y el sistema entra con la cuenta de demostración de ese rol, sin pedir credenciales.
- **A2 · Cerrar sesión:** desde cualquier sección, el usuario elige cerrar sesión y el sistema vuelve al inicio de sesión.
- **A3 · Sesión activa:** si el usuario cerró la app sin cerrar sesión, al volver a abrirla el sistema entra directo a la sección de su rol, sin pedir credenciales.

## Reglas

- El correo y la contraseña son obligatorios.
- Un usuario inactivo no puede entrar.
- Después de cerrar sesión, volver atrás no regresa a la app.

## Estados

- **Cargando:** mientras valida la cuenta, la opción "Iniciar sesión" muestra que está en proceso y no se puede volver a elegir.
- **Vacío:** si falta el correo o la contraseña, el sistema lo señala en el campo que falta.
- **Error:** si las credenciales no coinciden, el usuario ve "Correo o contraseña incorrectos" y puede intentar de nuevo.

## Datos

- Correo, contraseña, nombre del usuario, rol y tienda.
- La cuenta (correo y contraseña) está en Supabase Auth; el nombre, el rol y la tienda se leen de la tabla `usuario`. Las cuentas de demostración también son cuentas de Auth.

## Criterios de aceptación

```gherkin
Escenario: CA-1
  Dado un administrador con cuenta activa
  Cuando inicia sesión con su correo y contraseña
  Entonces ve el resumen de la cadena y su menú tiene Dashboard, Inventario e Historial de ventas

Escenario: CA-2
  Dado un cajero con cuenta activa
  Cuando inicia sesión
  Entonces ve el punto de venta de su tienda y su menú tiene Punto de venta, Stock de mi tienda y Mis ventas

Escenario: CA-3
  Dado el inicio de sesión
  Cuando el usuario elige "Demo cajero"
  Entonces entra como cajero de demostración sin escribir credenciales

Escenario: CA-4
  Dado un correo con una contraseña equivocada
  Cuando el usuario intenta entrar
  Entonces ve "Correo o contraseña incorrectos" y sigue en el inicio de sesión

Escenario: CA-5
  Dado un usuario dentro de la app
  Cuando cierra sesión
  Entonces vuelve al inicio de sesión y volver atrás no lo regresa a la app

Escenario: CA-6
  Dado un usuario que cerró la app sin cerrar sesión
  Cuando vuelve a abrirla
  Entonces entra directo a la sección de su rol sin escribir credenciales
```

## Fuera de alcance

- Recuperar la contraseña.
- Crear cuentas nuevas.
- Crear cuentas nuevas: se hace en F-12.

## Preguntas abiertas

- Ninguna.

## Historial

- 0.1.0 · 2026-11-07 · Primera versión.
- 0.2.0 · 2026-11-07 · Se agrega la historia de usuario y los criterios de aceptación pasan a Gherkin.
- 0.3.0 · 2026-11-28 · Los datos se leen y se guardan en Supabase.
- 0.3.1 · 2026-11-30 · Se agrega RF-33 al encabezado de requisitos.