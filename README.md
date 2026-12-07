# nb-connect-demo

Стенд для [online-builder](https://github.com/Gromozeka-BI/online-builder). Повторяет интерфейс `scripts/online-builder.sh` из CrossPlatform (Nebosvod Connect), но вместо установщика кладёт маленькую текстовую заглушку.

- Версия — `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`). Release собирается с тега `vX.Y.Z-alpha`, Debug — с коммита `develop`, где версия появилась.
- Переменные: `platform` (`windows` / `linux`), `configuration` (`Release` / `Debug`), `registration_numbers` (через запятую, каждый `^[A-Z0-9]{7}$`, пусто — без ограничений), `BUILD_OUT`, `BUILD_VERSION`, `BUILD_TAG`.
- Результат: `nebosvod-connect_<версия>[_custom][_debug]_<amd64.deb|win-x64.exe>`.
- Шаги `restore`, `publish`, `package` пишутся в `BUILD_OUT/.progress`.
- Неверный вход — код 2, версия не совпала — код 1.

```bash
BUILD_OUT=$(mktemp -d) platform=windows configuration=Debug registration_numbers=RA737EP bash scripts/online-builder.sh
```
