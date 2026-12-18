# Fantasma: dotfiles para KDE Plasma 6

Configuración de escritorio para Fedora con KDE Plasma 6 en sesión Wayland.
Incluye el tema visual **Fantasma** (esquema de color, decoración de ventanas,
terminal, widgets, barra superior y pantalla de inicio de sesión) y **neko**,
una mascota de escritorio en pixel art.

![Escritorio con el tema Fantasma](docs/img/escritorio.jpg)

## Contenido del repositorio

| Ruta | Descripción |
|------|-------------|
| `fantasma/` | Tema completo y scripts `apply.sh` / `revert.sh`. Ver [fantasma/README.md](fantasma/README.md). |
| `bin/neko` | Mascota de escritorio (Python y PyQt6). |
| `install-neko.sh` | Instalador de la mascota con selección de especie. |
| `neko.toml.example` | Configuración de ejemplo de la mascota. |
| `autostart/neko.desktop` | Entrada de inicio automático de la mascota. |
| `kwin/kwinrulesrc` | Regla de KWin que muestra la mascota sin marco de ventana. |
| `zshrc.fantasma` | Archivo `.zshrc` de referencia (oh-my-zsh y starship). |
| `docs/img/` | Imágenes de esta documentación. |

## Requisitos

- Fedora con KDE Plasma 6 en sesión Wayland.
- Paquetes: `zsh`, `papirus-icon-theme`, `bat`, `fzf`, `zoxide`, `python3-pyqt6`.
- Opcional: el plugin de fondo `plasma-smart-video-wallpaper-reborn` para el
  fondo animado. Sin él se aplica un fondo estático.

## Instalación

```bash
sudo dnf install -y zsh papirus-icon-theme bat fzf zoxide python3-pyqt6

./fantasma/apply.sh      # aplica el tema completo
./install-neko.sh        # instala la mascota de escritorio
```

`apply.sh` aplica el esquema de color, los iconos, la decoración de ventanas,
el perfil de Konsole, el prompt, los widgets, el fondo, la pantalla de bloqueo,
los ajustes de Dolphin y el tema de inicio de sesión SDDM. Solo solicita
permisos de administrador para instalar el tema SDDM. La primera ejecución
guarda la configuración previa en `fantasma/backup/`, que `fantasma/revert.sh`
utiliza para restaurarla.

## Entorno

### Fondos de pantalla

| Fondo animado (video) | Glitch | Fantasma |
|:---:|:---:|:---:|
| ![Fondo animado](docs/img/fondo-video.jpg) | ![Fondo glitch](docs/img/fondo-glitch.jpg) | ![Fondo Fantasma](docs/img/fondo-fantasma.jpg) |
| `wallpaper/wallpaper.mp4` | `wallpaper/fantasma-glitch.png` | `wallpaper/fantasma.png` |

`apply.sh` aplica el fondo animado si el plugin de video está instalado; en
caso contrario aplica el fondo glitch, que también se usa en la pantalla de
bloqueo.

### Barra superior

![Barra superior](docs/img/barra-islas.png)

Widget `org.fantasma.islands`, compuesto por grupos flotantes ("islas"):
acciones rápidas (lanzador, ajustes, captura de pantalla y apagado),
escritorios virtuales numerados en kanji, reloj con el clima, iconos de las
aplicaciones en segundo plano e indicadores del sistema (CPU, memoria,
volumen, red, Bluetooth, batería y distribución de teclado).

### Widgets de escritorio

![Widgets de escritorio](docs/img/widgets.jpg)

| Widget | Función |
|--------|---------|
| `org.fantasma.vinyl` | Reproductor multimedia (MPRIS) con disco giratorio, progreso y controles. |
| `org.fantasma.frame` | Marco de fotos que alterna las imágenes de `~/Pictures/wallpaper` cada 12 segundos. |
| `org.fantasma.stats` | Gráfica de CPU, GPU, memoria y temperatura, con disco, red, batería y tiempo encendido. |
| `org.fantasma.clock` | Reloj de gran formato con día y fecha. |

En la captura, el contenido del marco de fotos se sustituyó por el fondo
glitch para no mostrar imágenes personales.

## Mascota de escritorio

`neko` muestra una mascota en la esquina superior derecha de la pantalla que
reacciona al estado del sistema. Hay cinco mascotas disponibles; la imagen
muestra cada una en sus siete estados.

![Mascotas y estados](docs/img/mascotas.png)

### Mascotas

| Nombre | Identificador | Descripción |
|--------|---------------|-------------|
| Gato | `gato` | Gato blanco con collar y cola larga, sobre cama morada. Mascota predeterminada. |
| Pug | `perro` | Pug de pelaje leonado con hocico oscuro y cola enroscada, sobre cama morada. |
| Conejo | `conejo` | Conejo blanco de orejas largas con cola de pompón, sobre cama morada. |
| Sabrina | `sabrina` | Gata calicó (negro, blanco y naranja) sobre cama blanca, morada y gris. |
| Ajolote | `ajolote` | Ajolote rosa con branquias externas y cola ondulante, sin cama. |

### Estados

El estado del sistema se evalúa cada 3 segundos. Si se cumplen varias
condiciones a la vez, la prioridad es: enojado, calor, preocupado, feliz.

| Estado | Indicador | Condición |
|--------|-----------|-----------|
| Reposo | Ninguno | Estado predeterminado cuando no se cumple ninguna otra condición. En reposo, la mascota realiza gestos aleatorios (salto, inclinación, balanceo y estiramiento) cada 6 a 14 segundos. |
| Parpadeo | Ninguno | Cierre breve de los ojos, de forma periódica (cada 4 a 6 segundos) durante el reposo. |
| Dormido | `z z` | Uso de CPU inferior al 8 % durante 40 segundos continuos. Todas las mascotas se acuestan, salvo el ajolote, que cierra los ojos. Despierta al pasar el cursor o al hacer clic. |
| Enojado | `!!` | Uso de CPU superior al 75 %. |
| Calor | `~~` | Temperatura máxima de las zonas térmicas superior a 75 °C. |
| Preocupado | `?!` | Batería igual o inferior al 20 % sin cargador conectado. |
| Feliz | Corazón | Batería en carga. |

Los umbrales indicados son los valores predeterminados y pueden modificarse
en el archivo de configuración.

### Interacción

| Acción | Resultado |
|--------|-----------|
| Pasar el cursor | Despierta a la mascota y realiza un balanceo. |
| Clic izquierdo | Salto. |
| Arrastrar con clic izquierdo | Mueve la mascota por la pantalla. |
| Doble clic | Cierra la mascota. |
| Clic derecho | Menú con las opciones *Ocultar 1 hora* y *Salir*. |

### Instalación y selección

```bash
./install-neko.sh               # muestra un menú para elegir la mascota
./install-neko.sh sabrina       # instala la mascota indicada sin menú
./install-neko.sh --desinstalar # elimina el programa y el inicio automático
bin/neko --mascota ajolote      # ejecuta una mascota sin instalarla
```

El instalador copia el programa a `~/.local/bin/neko`, registra el inicio
automático, guarda la mascota elegida en `~/.config/neko.toml` y añade la
regla de ventana de KWin sin modificar las reglas existentes. Para cambiar de
mascota basta con volver a ejecutarlo.

### Configuración

`~/.config/neko.toml` es opcional; `neko.toml.example` contiene todas las
opciones con sus valores predeterminados.

| Sección | Clave | Predeterminado | Descripción |
|---------|-------|----------------|-------------|
| `[ajustes]` | `mascota` | `"gato"` | Mascota mostrada: `gato`, `perro`, `conejo`, `sabrina` o `ajolote`. |
| `[ajustes]` | `cpu_alta` | `75` | Porcentaje de CPU que activa el estado enojado. |
| `[ajustes]` | `temp_alta` | `75` | Temperatura en °C que activa el estado de calor. |
| `[ajustes]` | `bateria_baja` | `20` | Porcentaje de batería que activa el estado preocupado. |
| `[ajustes]` | `cpu_dormir` | `8` | Porcentaje de CPU bajo el cual se considera inactividad. |
| `[ajustes]` | `dormir_tras` | `40` | Segundos de inactividad antes de dormir. |
| `[colores]` | `pelaje`, `claro`, `sombra`, `borde`, `hocico`, `nariz` | Según la mascota | Colores en formato `#rrggbb` que sustituyen a los de la paleta de la mascota. |

## Notas

- Todas las rutas son relativas a `$HOME`, por lo que el repositorio puede
  clonarse en cualquier carpeta y usarse con cualquier usuario.
- La posición de los widgets está calculada para una pantalla de 1536×864; en
  otras resoluciones puede ser necesario reubicarlos manualmente.
- El avatar de la pantalla de inicio de sesión se toma de
  `/var/lib/AccountsService/icons/<usuario>` según el último usuario que
  inició sesión.
- El color de la barra de título se aplica tras cerrar sesión e iniciarla de
  nuevo una vez.
- El fondo animado aumenta el uso de CPU de `plasmashell`. En equipos
  modestos se recomienda un fondo estático.
