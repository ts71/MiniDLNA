# MiniDLNA 1.1.5 для Synology DS214+ (DSM 7)

Ручная установка MiniDLNA 1.1.5 на Synology DS214+ под DSM 7.x.

DSM 7 блокирует установку через Package Center пакетов, запрашивающих запуск от `root`. Пакет Nimloth (`minidlna-1.1.5-2.armadaxp.spk`) требует root, поэтому установлен вручную: бинарник и bundled-библиотеки размещены в пользовательском разделе, автозапуск — через DSM Task Scheduler.

## Требования

| Параметр | Требование |
|---|---|
| Архитектура CPU | **armv7l** (ARM EABI5) — Marvell Armada XP / PJ4Bv7 |
| Совместимые модели | DS214+, DS214, DS213+, DS413+ и другие на Marvell Armada XP |
| DSM | 6.x или 7.x (на DSM 7 — только ручная установка, Package Center блокирует) |
| RAM | от 256 МБ (MiniDLNA легковесен, на DS214+ с 1 ГБ работает без проблем) |
| Права | root (для запуска от root через Task Scheduler) |

> Бинарник **не подходит** для моделей на Intel Atom (x86/x86_64), Realtek RTD (arm64), Annapurna Labs Alpine (arm64) и других архитектурах.

## Целевое устройство

| Параметр | Значение |
|---|---|
| NAS | Synology DS214+ |
| CPU | Marvell Armada XP (armv7l / armadaxp) |
| DSM | 7.1.1-42962 Update 9 |
| Веб-интерфейс | http://172.16.10.3:8200 |

## Файлы репозитория

| Файл | Описание |
|---|---|
| `minidlna.conf` | **Рабочий конфиг** — адаптирован под DS214+: правильные пути, сетевой интерфейс `bond0` |
| `minidlna.conf.orig` | **Оригинальный конфиг** из пакета Nimloth — содержит пути для Package Center (`/volume1/@appstore/minidlna/`) и интерфейс `eth0` |
| `start.sh` | Стартовый скрипт (идемпотентный — не запускает второй экземпляр) |
| `minidlna_ctl` | Скрипт управления `start\|stop\|restart\|status` — обёртка над `start.sh` (на NAS не задаётся при установке — скопировать вручную, см. «Управление») |

## Изменения в конфиге относительно оригинала

| Параметр | Оригинал (`minidlna.conf.orig`) | Рабочий (`minidlna.conf`) |
|---|---|---|
| `network_interface` | `eth0` | `bond0` (DS214+ использует LACP bond) |
| `db_dir` | `/volume1/@appstore/minidlna/var/cache` | `/volume1/HDD1/minidlna/var/cache` |
| `log_dir` | `/volume1/@appstore/minidlna/var/log` | `/volume1/HDD1/minidlna/var/log` |
| `media_dir` фильмы | `04_FILMS/01 Художественные` и др. | `04_FILMS/01_ФИЛЬМЫ` и др. (реальные имена папок) |
| `album_art_names` | с `Thumb.jpg/thumb.jpg`, без `Front.jpg/front.jpg` | `Thumb.jpg/thumb.jpg` заменены на `Front.jpg/front.jpg` |

## Структура на NAS

```
/volume1/HDD1/minidlna/
├── sbin/minidlnad          # бинарник MiniDLNA 1.1.5 (ARM EABI5)
├── lib/                    # все .so библиотеки (bundled)
├── bin/import-environment  # env-хелпер из оригинального пакета
├── etc/minidlna.conf       # рабочий конфиг
├── var/
│   ├── cache/              # БД MiniDLNA (files.db)
│   ├── log/minidlna.log    # лог
│   └── run/minidlna.pid    # PID-файл
├── start.sh                # скрипт запуска
└── minidlna_ctl            # (опционально) управление start/stop/restart/status
```

## Установка

### 1. Подготовка бинарника

Источник: `minidlna-1.1.5-2.armadaxp.spk` (пакет Nimloth для armadaxp).  
SPK-файл — это tar-архив. Внутри: `INFO`, `scripts/`, `package.tgz`.  
`package.tgz` — tar.gz с бинарником, библиотеками и конфигом.

```bash
# На NAS (от root)
mkdir -p /volume1/HDD1/minidlna
cd /volume1/HDD1/minidlna

# Распаковать package.tgz из SPK
# (предварительно передать package.tgz на NAS)
tar xzf package.tgz
rm package.tgz

# Создать нужные директории
mkdir -p var/run var/log var/cache

# Установить права на бинарник
chmod 755 sbin/minidlnad

# Скопировать стартовый скрипт
cp /path/to/start.sh /volume1/HDD1/minidlna/start.sh
chmod 755 /volume1/HDD1/minidlna/start.sh
```

### 2. Конфигурация

```bash
# Скопировать рабочий конфиг (из этого репозитория)
cp minidlna.conf /volume1/HDD1/minidlna/etc/minidlna.conf
```

Отредактировать пути `media_dir` под свою структуру директорий.

### 3. Автозапуск через DSM Task Scheduler

DSM → Панель управления → Планировщик задач → Создать → **Триггерное задание**:

| Параметр | Значение |
|---|---|
| Событие | Загрузка |
| Пользователь | root |
| Команда | `bash /volume1/HDD1/minidlna/start.sh` |

### 4. Запуск

```bash
bash /volume1/HDD1/minidlna/start.sh
```

## Параметры minidlna.conf

| Параметр | Описание |
|---|---|
| `port` | Порт HTTP (описания, SOAP, передача медиа). По умолчанию `8200` |
| `network_interface` | Сетевой интерфейс для прослушивания. На DS214+ — `bond0` (LACP bond eth0+eth1) |
| `media_dir` | Директория с медиафайлами. Префикс типа: `A` — аудио, `V` — видео, `P` — фото. Допускается несколько строк |
| `friendly_name` | Имя сервера, отображаемое на клиентах |
| `db_dir` | Директория для базы данных (`files.db`) и кэша обложек |
| `log_dir` | Директория для лог-файла |
| `log_level` | Уровень логирования по секциям: `off`, `fatal`, `error`, `warn`, `info`, `debug` |
| `album_art_names` | Список имён файлов обложек (через `/`), которые MiniDLNA ищет в папках |
| `inotify` | Мониторинг изменений файловой системы в реальном времени (`yes`/`no`) |
| `strict_dlna` | Строгое соответствие стандарту DLNA. При `yes` — масштабирование JPEG на сервере |
| `root_container` | Корневой контейнер: `.` — стандартный, `B` — Browse Directory, `M` — Music, `V` — Video, `P` — Pictures |
| `serial` | Серийный номер, передаваемый клиентам в XML-описании |
| `model_number` | Номер модели, передаваемый клиентам |
| `enable_tivo` | Поддержка TiVo HMO (`.jpg` и `.mp3` стриминг) |
| `notify_interval` | Интервал SSDP-уведомлений в секундах (по умолчанию 895) |
| `max_connections` | Максимальное количество одновременных подключений (по умолчанию 50) |
| `wide_links` | Разрешить симлинки, указывающие за пределы `media_dir` |
| `merge_media_dirs` | Объединить содержимое всех `media_dir` в корневом контейнере |

## Управление

### minidlna_ctl (рекомендуется)

Скрипт не входит в базовую установку — скопировать из репозитория на NAS:

```bash
cp minidlna_ctl /volume1/HDD1/minidlna/minidlna_ctl
chmod 755 /volume1/HDD1/minidlna/minidlna_ctl
```

```bash
/volume1/HDD1/minidlna/minidlna_ctl start    # запуск (если уже работает — no-op)
/volume1/HDD1/minidlna/minidlna_ctl stop     # остановка с эскалацией до SIGKILL
/volume1/HDD1/minidlna/minidlna_ctl restart
/volume1/HDD1/minidlna/minidlna_ctl status
```

### Напрямую

```bash
# Запуск (идемпотентный — так же запускает Task Scheduler)
bash /volume1/HDD1/minidlna/start.sh

# Остановка
kill $(cat /volume1/HDD1/minidlna/var/run/minidlna.pid)

# Принудительное пересканирование медиатеки
kill $(cat /volume1/HDD1/minidlna/var/run/minidlna.pid)
sleep 2
export LD_LIBRARY_PATH=/volume1/HDD1/minidlna/lib
/volume1/HDD1/minidlna/sbin/minidlnad \
  -f /volume1/HDD1/minidlna/etc/minidlna.conf \
  -P /volume1/HDD1/minidlna/var/run/minidlna.pid -R

# Лог
tail -f /volume1/HDD1/minidlna/var/log/minidlna.log
```

## Происхождение бинарника

Источник: пакет `minidlna-1.1.5-2.armadaxp.spk` от Nimloth (synology.nimloth.pl), 2016 г.  
Бинарник скомпилирован для Marvell Armada XP (armv7l, ARM EABI5) — подходит для DS214+, DS214, DS213+ и других устройств на том же CPU.

SPK-файлы не хранятся в репозитории (бинарные, >5 МБ) — доступны в [Releases](../../releases).

## Лицензия

MiniDLNA распространяется под лицензией [GNU GPL v2](LICENSE).  
Исходный код MiniDLNA: https://sourceforge.net/projects/minidlna/
