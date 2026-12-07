# nb-connect-demo

Стенд для [online-builder](https://github.com/Gromozeka-BI/online-builder). Повторяет интерфейс сборки Nebosvod Connect (CrossPlatform), но вместо установщика кладёт маленькую текстовую заглушку.

- Версия — тег `vX.Y.Z-alpha` или `Directory.Build.props`.
- `bash scripts/online-builder.sh` читает `platform` (`windows` / `linux`), `configuration` (`Release` / `Debug`), `registration_numbers` (через запятую, пусто — без ограничений) и `BUILD_OUT`.
- Результат: `nebosvod-connect_<версия>[_<список>]_amd64.deb` или `_win-x64.exe`. `<список>` — номера через `-`, если их не больше трёх, иначе `custom`.
- Шаги `restore`, `build`, `package` пишутся в `BUILD_OUT/.progress`.

```bash
BUILD_OUT=$(mktemp -d) platform=windows registration_numbers=RA737EP bash scripts/online-builder.sh
```
