# 🚀 Mini HelpDesk v2 — Руководство по запуску

## Стек
- **Flutter** (Dart, null-safety)
- **Supabase** (PostgreSQL + Auth)
- **Provider** (state management)

---

## Шаг 1 — Создать проект Supabase (5 мин)

1. Зайди на **[supabase.com](https://supabase.com)** → Sign In (через GitHub)
2. New Project → придумай имя и пароль БД → Create Project
3. Подождать ~1 минуту пока создаётся

---

## Шаг 2 — Создать таблицы в БД

1. В Supabase → **SQL Editor** → New Query
2. Вставь содержимое файла **`SUPABASE_SETUP.sql`**
3. Нажми **RUN**

---

## Шаг 3 — Получить ключи API

1. Supabase Dashboard → **Settings → API**
2. Скопируй:
   - `Project URL` → вставь в `main.dart` как `_supabaseUrl`
   - `anon public` key → вставь в `main.dart` как `_supabaseKey`

```dart
// lib/main.dart — найди эти строки и замени:
const _supabaseUrl = 'https://XXXXXXXXXXXXXXXX.supabase.co';
const _supabaseKey = 'eyJhbGci...';
```

---

## Шаг 4 — Создать Flutter проект и запустить

```bash
# Создай новый Flutter проект
flutter create mini_helpdesk_v2

# Скопируй lib/ и pubspec.yaml из архива в mini_helpdesk_v2/

# Установи зависимости
cd mini_helpdesk_v2
flutter pub get

# Запусти
flutter run
```

---

## Шаг 5 — Создать первого Admin

1. Запусти приложение → зарегистрируйся через форму
2. В Supabase → **Table Editor → profiles**
3. Найди свою запись → измени `role` с `user` на `admin`
4. Перезайди в приложение — появится иконка ⚙️ в шапке

---

## Роли пользователей

| Роль | Может |
|------|-------|
| **user** | Создавать заявки, видеть только свои |
| **operator** | Видеть все заявки, менять статус, назначать исполнителя |
| **admin** | Всё + удалять заявки + управление пользователями + экспорт |

---

## Структура проекта

```
lib/
├── main.dart                          ← точка входа, тема, роутинг
├── models/
│   ├── app_user.dart                  ← модель пользователя + enum UserRole
│   └── ticket.dart                    ← модель заявки + enum статус/приоритет
├── services/
│   ├── supabase_service.dart          ← все запросы к Supabase
│   └── export_service.dart            ← экспорт в CSV
├── providers/
│   ├── auth_provider.dart             ← сессия, авторизация
│   ├── ticket_provider.dart           ← заявки
│   └── user_provider.dart             ← пользователи (для admin)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── admin/
│   │   ├── admin_screen.dart          ← статистика + действия
│   │   └── user_management_screen.dart
│   ├── home_screen.dart
│   ├── create_ticket_screen.dart
│   └── ticket_detail_screen.dart
└── widgets/
    └── ticket_card.dart               ← карточка + AppColors
```
