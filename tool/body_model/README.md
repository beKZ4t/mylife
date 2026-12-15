# 3D-модель тела

`assets/body/body.bin` собирается из ассетов [MakeHuman](https://github.com/makehumancommunity/makehuman)
(лицензия CC0, текст в `assets/body/LICENSE.md`). Исходники в репозиторий не входят.

1. Скачать в один каталог `SRC` из `makehuman/data/`: `3dobjs/base.obj`, `rigs/default.mhskel`,
   `rigs/default_weights.mhw` и файлы `.target`, перечисленные в `TARGETS` в `shape.py`
   (лежат в `targets/`, подкаталоги не сохранять).
2. Собрать (Blender 5.3, около минуты):

       blender -b --python-exit-code 1 -P tool/body_model/build.py -- SRC assets/body/body.bin

`shape.py` — форма и поза, `build.py` — рельеф мышц, границы зон, ленты, маркеры, запекание затенения.
`preview.py` — контрольный рендер исходной формы. Порядок `ZONES` в `build.py` должен совпадать с
`BodyZone.all` в Dart; это проверяет `test/body_test.dart`.
