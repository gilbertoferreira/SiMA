# SiMA — Simple Monitor Advanced

A configurable desktop system monitor for KDE Plasma 6, using the native KSystemStats sensor service. No external polling commands, extra daemon or root privileges are required.

[Leia em português](README.pt-BR.md)

## Features

- Colour-coded per-core CPU usage chart with automatic core detection.
- Optional per-core frequency and temperature readings.
- Live CPU usage history.
- Searchable selection of native sensors, with custom labels and ordering.
- Text-only metrics for GPU, RAM, swap, NVMe, battery, network, fan speed, system versions and more, depending on hardware.
- Last valid readings remain visible while Plasma temporarily pauses sensors in desktop edit mode.
- Resizable desktop widget with English and Brazilian Portuguese UI.

## Installation

Download the `.plasmoid` package from [Releases](https://github.com/gilbertoferreira/SiMA/releases).

```bash
kpackagetool6 -t Plasma/Applet -i sima-0.1.2.plasmoid
```

To update an existing installation, replace `-i` with `-u`. Then add **SiMA (Simple Monitor Advanced)** from Plasma's widget explorer.

## Configuration

Right-click the widget and open its configuration. The Appearance page controls the title, update interval, history, frequency and per-core temperature. The Sensor Details page allows you to choose chart sensors (percentages, 0–100%) and separate text-only sensors. Disable automatic cores to customize the chart.

Not all sensors are present on every device. Unavailable readings are shown as an em dash. Different logical CPU entries may share a physical temperature sensor. The built-in fan ID is a preset; replace it with the applicable sensor on your hardware if needed.

## Build from source

```bash
git clone https://github.com/gilbertoferreira/SiMA.git
cd SiMA
bash build.sh
kpackagetool6 -t Plasma/Applet -i dist/sima-0.1.2.plasmoid
```

The script requires Python 3 and produces a self-contained ZIP-format plasmoid. SiMA requires KDE Plasma 6 and its KSystemStats QML sensor module. This is an early release, tested on Fedora KDE with Plasma 6.8.4; compatibility with other versions or hardware has not been exhaustively tested.

## Contributing

Issues and pull requests are welcome. When reporting a problem, please include the Plasma version, distribution, widget version, relevant sensor IDs and any QML error.

## License and acknowledgements

GPL-3.0-or-later; see [COPYING](COPYING). SiMA is a separate applet, inspired by KDE's system monitor sensors and the [Simple System Monitor Plasma 6 port](https://github.com/krumbinet/plasma-simplemonitor6). Its data comes from KDE's [KSystemStats](https://github.com/KDE/ksystemstats) and [libksysguard](https://github.com/KDE/libksysguard).
