# Fantasma: tema para KDE Plasma 6

Tema de escritorio de estilo cyberpunk para KDE Plasma 6 en Wayland (Fedora).
Combina elementos inspirados en la interfaz de Cyberpunk 2077 (franjas de
advertencia y esquinas cortadas) con motivos de Tokio y caracteres kanji. El
carácter principal del tema es **幻** (ilusión, fantasma).

El diseño prioriza la comodidad visual para personas con astigmatismo: fondos
oscuros con color en lugar de negro puro, acentos desaturados y ausencia de
efectos de resplandor.

![Escritorio con el tema Fantasma](../docs/img/escritorio.jpg)

## Paleta

| Rol | Color |
|-----|-------|
| Fondo | `#121019` |
| Superficie | `#20182a` |
| Rosa | `#ff7fb8` |
| Violeta (acento) | `#c88ff0` |
| Cian | `#3ad6e6` |
| Ámbar | `#eacb52` |
| Texto | `#e6e0ea` |

## Uso

```bash
./apply.sh     # aplica el tema completo; puede ejecutarse varias veces
./revert.sh    # restaura la configuración anterior
```

En su primera ejecución, `apply.sh` guarda la configuración vigente en
`backup/`, que `revert.sh` utiliza para restaurarla. La fuente
JetBrainsMono Nerd Font y `starship` se instalan en `~/.local` sin permisos de
administrador; solo la instalación del tema SDDM los requiere.

## Componentes

### Apariencia general

| Componente | Ubicación | Descripción |
|------------|-----------|-------------|
| Esquema de color | `color-schemes/Fantasma.colors` | Esquema de Plasma con acento violeta. |
| Tema global | `look-and-feel/org.fantasma.desktop/` | Agrupa el esquema de color, los iconos y la decoración de ventanas. |
| Estilo de Plasma | `desktoptheme/Fantasma/` | Redefine únicamente `widgets/background` con el aspecto de la barra superior (radio 13, fondo translúcido, borde de 1 px, sin sombra). El resto se hereda del tema predeterminado. |
| Decoración de ventanas | `aurorae/themes/fantasma/` | Tema Aurorae con barra de título violeta plana, borde rosa, esquinas rectas y botones minimalistas. Si se desactiva Aurorae, Breeze conserva la barra violeta. |
| Iconos | Papirus-Dark | Instalados con carpetas en color violeta (`papirus-folders -C violet`). |
| Escritorios virtuales | Configuración de KWin | Cinco escritorios numerados en kanji: 一 二 三 四 五. |
| Atajos de mosaico | Configuración de KWin | Cuartos de pantalla con Meta+U, Meta+I, Meta+J y Meta+K. |

### Terminal

| Componente | Ubicación | Descripción |
|------------|-----------|-------------|
| Konsole | `konsole/` | Esquema de colores y perfil predeterminado con JetBrainsMono Nerd Font y opacidad de 0.6, sin desenfoque. |
| Prompt | `starship/starship.toml` | Prompt de starship con el carácter 幻 y segmentos sin iconos. |
| Shell | `zshrc.fantasma` | Archivo `.zshrc` de referencia. |

### Fondos de pantalla

| Fondo animado (video) | Glitch | Fantasma |
|:---:|:---:|:---:|
| ![Fondo animado](../docs/img/fondo-video.jpg) | ![Fondo glitch](../docs/img/fondo-glitch.jpg) | ![Fondo Fantasma](../docs/img/fondo-fantasma.jpg) |
| `wallpaper/wallpaper.mp4` | `wallpaper/fantasma-glitch.png` | `wallpaper/fantasma.png` |

El fondo animado requiere el plugin `plasma-smart-video-wallpaper-reborn`;
sin él, `apply.sh` aplica el fondo glitch, que también se utiliza en la
pantalla de bloqueo. Los fondos estáticos se generan a partir de sus archivos
SVG:

```bash
rsvg-convert -w 3840 -h 2160 wallpaper/fantasma.svg -o wallpaper/fantasma.png
rsvg-convert -w 3840 -h 2160 wallpaper/fantasma-glitch.svg -o wallpaper/fantasma-glitch.png
```

### Barra superior

![Barra superior](../docs/img/barra-islas.png)

El widget `org.fantasma.islands` (`widgets/plasmoids/org.fantasma.islands/`)
sustituye al panel superior de Plasma. Es un único widget QML de ancho
completo, basado en el diseño de las islas de Quickshell de
[ilyamiro](https://github.com/ilyamiro/nixos-configuration) y reescrito para
Plasma. Se ubica en la capa del escritorio, por lo que permanece fijo y las
ventanas maximizadas se muestran por encima. Se compone de las siguientes
islas:

| Isla | Contenido |
|------|-----------|
| Acciones | Lanzador (KRunner), ajustes del sistema, captura de pantalla y apagado. |
| Escritorios | Escritorios virtuales en kanji con indicador animado del escritorio activo y marcas de ocupación. |
| Reloj | Hora, fecha y clima obtenido de wttr.in. |
| Aplicaciones | Iconos StatusNotifier de las aplicaciones en segundo plano. |
| Sistema | CPU, memoria, volumen (ajustable con la rueda del ratón), red, Bluetooth, batería, distribución de teclado e historial del portapapeles. |
| Notificaciones | Applet estándar `org.kde.plasma.notifications` en el extremo derecho. |

Los datos del sistema los proporciona el script `widgets/bin/fantasma-islands`,
instalado en `~/.local/bin`. Al pulsar un icono de aplicación, la activación
se realiza por DBus; para elementos sin método `Activate` (como Spotify) se
recurre a la orden MPRIS `Raise` y, como último recurso, se lanza la
aplicación. Limitación conocida: los menús dbusmenu de los elementos de tipo
ayatana no se muestran, ya que requieren un host en C++.

### Widgets de escritorio

![Widgets de escritorio](../docs/img/widgets.jpg)

Los widgets se encuentran en `widgets/plasmoids/`, se instalan con
`kpackagetool6` y `apply.sh` los coloca mediante un script de Plasma.

| Widget | Función |
|--------|---------|
| `org.fantasma.vinyl` | Reproductor multimedia (MPRIS) con disco giratorio, barra de progreso y controles. |
| `org.fantasma.frame` | Marco de fotos que alterna las imágenes de `~/Pictures/wallpaper` cada 12 segundos. |
| `org.fantasma.stats` | Gráfica de CPU, GPU, memoria y temperatura, con uso de disco, red, batería y tiempo encendido. Utiliza el script `widgets/bin/fantasma-stats`. |
| `org.fantasma.clock` | Reloj de gran formato con día y fecha. |

En la captura, el contenido del marco de fotos se sustituyó por el fondo
glitch para no mostrar imágenes personales.

### Inicio de sesión

El tema SDDM (`sddm/themes/fantasma/`) dibuja el fondo en QML y muestra el
avatar del último usuario que inició sesión, tomado de
`/var/lib/AccountsService/icons/`.

## Requisitos

- KDE Plasma 6 en Wayland, con `kwriteconfig6`, `kpackagetool6` y las
  herramientas `plasma-apply-*` incluidas en KDE.
- Fuente `Noto Sans CJK JP` para los caracteres kanji.
- `curl` y `rsvg-convert`.

## Notas

- La posición de los widgets está calculada para una pantalla de 1536×864. En
  otras resoluciones puede ser necesario reubicarlos manualmente la primera
  vez.
- El color de la barra de título se aplica tras cerrar sesión e iniciarla de
  nuevo una vez, ya que KWin conserva en caché el color de la decoración.
- Tras aplicar el tema global, `revert.sh` restaura el esquema de color, el
  acento, los iconos, el radio de las esquinas, el perfil de Konsole y el
  estilo de Plasma. Los widgets, el fondo y la línea añadida a `~/.zshrc` se
  conservan y deben retirarse manualmente.
