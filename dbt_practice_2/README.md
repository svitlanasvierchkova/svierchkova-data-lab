# Просунутий рівень dbt · мережа автосалонів

Тека car_sales вже містить базовий проєкт. Копіювати «Основи dbt» не потрібно.

## Запуск

Потрібні Python 3, dbt Core 1.12 з dbt-postgres, доступ до реєстру пакетів і навчальний PostgreSQL 18 у контейнері pg-car-sales (localhost, порт 5440, база car_sales). Використовуйте початкові raw.sales і raw.payments з попередньої практичної. Перед початком у базі не повинно бути платежу 259 або знімка sales_snapshot, а дата видачі угоди 10116 має бути порожньою.

Задайте DBT_PASSWORD у середовищі термінала. З розпакованої теки, де лежить run.py, запустіть один раз

    python run.py --apply

Скрипт виконає dbt deps, debug, seed, побудує моделі, збере результати з target/run_results.json і запише їх замість маркерів у checks.sql. Після квітневого звіту він відновить вітрину за весь період. Команда dbt deps створить car_sales/package-lock.yml.

Прапорець --apply дозволяє додати платіж 259 і змінити дату видачі угоди 10116. Скрипт перевіряє наявність першої версії угоди перед UPDATE. Без прапорця запуск зупиняється перед INSERT. Не запускайте весь checks.sql повторно, бо він містить обидві зміни даних. Якщо після INSERT сталася помилка, перевірте стан бази й продовжуйте з пропущеного кроку вручну.

## Ручний порядок виконання

З теки car_sales після встановлення DBT_PASSWORD виконуйте команди нижче. SQL виконуйте окремо у клієнті PostgreSQL. Перенесіть фактичні значення в checks.sql.

    dbt deps
    dbt debug
    dbt seed
    dbt run --select +fct_sales
    # Виконайте SELECT завдання 1.
    dbt run --select brand_monthly_revenue
    dbt run --select brand_monthly_revenue --vars '{"report_start_date":"2026-04-01"}'
    dbt run --select brand_monthly_revenue
    dbt run --select dim_date
    dbt run --select +fct_payments --full-refresh
    # Виконайте INSERT завдання 4.2.
    dbt run --select fct_payments
    dbt run --select fct_payments --full-refresh
    dbt snapshot --select sales_snapshot
    # Виконайте UPDATE завдання 5.2.
    dbt snapshot --select sales_snapshot
    # Виконайте останній SELECT завдання 5.2.

До Git додайте car_sales з package-lock.yml та заповнений checks.sql. Переконайтеся, що маркерів @...@ не залишилося. Допоміжні run.py, checks.template.sql і README.md можна залишити поза репозиторієм.
