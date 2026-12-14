# Основи dbt · мережа автосалонів

Потрібні dbt Core 1.12, dbt-postgres, Python 3 і навчальний контейнер pg-car-sales на порту 5440. Завантажте вихідні файли за умовою практичної, якщо raw.sales і raw.payments ще не створено. Задайте DBT_PASSWORD у середовищі термінала.

З теки, де лежить checks.sql, виконайте команду

    python finish.py

Скрипт виконає dbt debug, dbt seed, dbt run і dbt docs generate. Він перевірить граф за manifest.json, запише кількість рядків із результату запуску dim_car та марку з найбільшою виручкою в checks.sql. Скрипт не змінює raw.

Для перегляду документації виконайте

    cd car_sales
    dbt docs serve

Відкрийте stg_payments і натисніть кнопку графа залежностей. Перевірте зв’язки з обома вимірами та fct_sales. Здайте car_sales/ і оновлений checks.sql. Файли README.md та finish.py допоміжні.
