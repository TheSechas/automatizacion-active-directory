# Automatización de Active Directory con PowerShell

Laboratorio de ASIR que monta un dominio de Windows Server y crea su estructura desde un CSV: 4 unidades organizativas (OU), 20 grupos y 1000 registros de usuario ficticios.

## Qué hace

1. Configura la red y el nombre de dos servidores y los promociona a controladores de dominio.
2. Crea las OU, los grupos y los usuarios a partir de `datos_usuarios.csv`.
3. Lista el resultado y permite limpiar el laboratorio.

```mermaid
flowchart LR
    CSV["datos_usuarios.csv"] --> OU["CreateOU.ps1<br/>4 OU"]
    OU --> G["Groups.ps1<br/>20 grupos"]
    G --> U["Users.ps1<br/>usuarios"]
    U --> AD[("Active Directory<br/>aso.local")]
    DC1["DC01"] <-->|replicación| DC2["DC02"]
    AD --- DC1
```

## Resultado

Capturas del laboratorio original, en Windows Server:

**Las cuatro OU, creadas desde el CSV**

![Salida de CreateOU.ps1 con las OU ourense, lugo, vigo y santiago](img/crear-ou.png)

**Los 20 grupos, cada uno en su OU**

![Listado de los 20 grupos con su OU](img/grupos.png)

**Usuarios creados y añadidos a su grupo**

![Salida del script de usuarios](img/usuarios.png)

## Requisitos

- Dos máquinas virtuales con Windows Server en la misma red interna (por ejemplo, en VirtualBox).
- PowerShell como administrador.
- Haber revisado las IP y el nombre del adaptador en `ConfigureDC01.ps1` y `ConfigureDC02.ps1`.

## Uso

### 1. Crear el dominio

Primero en DC01 y, cuando termine, en DC02:

```powershell
.\1-dominio\ConfigureDC01.ps1
.\1-dominio\ConfigureDC02.ps1
```

El script cambia el nombre, reinicia y continúa al iniciar sesión como administrador. Las contraseñas se piden en ese momento.

> Si clonas una máquina virtual para crear la segunda, ejecuta antes `sysprep /generalize` para que no compartan el mismo SID.

### 2. Crear OU, grupos y usuarios

En DC01 y en este orden:

```powershell
cd 2-usuarios
.\CreateOU.ps1 -Source .\datos_usuarios.csv
.\Groups.ps1 -Source .\datos_usuarios.csv
.\Users.ps1 -Source .\datos_usuarios.csv
```

`Users.ps1` pide una contraseña inicial. Cada usuario tendrá que cambiarla en su primer inicio de sesión.

### 3. Comprobar

```powershell
.\MostrarGroups.ps1
.\MostrarUsers.ps1
```

### 4. Limpiar

`-WhatIf` enseña lo que se borraría, sin borrar nada:

```powershell
cd ..\3-limpieza
.\BorrarUsers.ps1 -WhatIf
.\BorrarUsers.ps1
.\BorrarGroups.ps1
```

## Estructura

| Carpeta | Contenido |
|---|---|
| `1-dominio` | Red, nombre y promoción de los controladores de dominio |
| `2-usuarios` | OU, grupos, usuarios, listados y CSV |
| `3-limpieza` | Borrado de usuarios y grupos |
| `img` | Capturas de esta página |
| `docs` | Memorias originales de clase, con capturas |

Las memorias de `docs` explican la primera versión de los scripts, así que parte del código ha cambiado. También documentan una relación de confianza entre dos bosques, `aso.local` y `local.aso`.

## Decisiones

- **Sin contraseñas en el código:** se piden al ejecutar.
- **Grupos con el nombre de su OU** (`sistemas-vigo`): el nombre de cuenta de un grupo no se puede repetir en el dominio.
- **Nombres repetidos:** si dos personas se llaman igual, se numeran (`hailey.hall`, `hailey.hall2`). El número depende del orden del CSV, así que las filas nuevas van al final.
- **Máximo 20 caracteres:** es el [límite de Active Directory](https://learn.microsoft.com/en-us/windows/win32/adschema/a-sAMAccountName) para el nombre de usuario. Los más largos se recortan.
- **Se puede ejecutar varias veces:** lo que ya existe se salta.

## Estado

- **Versión original:** hecha y probada en clase con Windows Server en máquinas virtuales. Las capturas de esta página son de esa versión.
- **Versión actual:** es una reorganización posterior. Los scripts se han probado con los comandos de Windows simulados (1000 usuarios creados de 1000), pero falta repetir la prueba en un Windows Server real. Haz una instantánea antes de usarla.

## Autor

Sergio González García · [Portfolio](https://thesechas.github.io/ResponsivePortofolioDesing/) · [LinkedIn](https://www.linkedin.com/in/sergio-gonz%C3%A1lez-garc%C3%ADa-56796523a)
