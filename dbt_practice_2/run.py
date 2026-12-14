"""Run in the same Python environment as dbt-postgres."""
import json
import os
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parent
project = root / 'car_sales'
if not os.getenv('DBT_PASSWORD'):
    sys.exit('Задайте DBT_PASSWORD.')
os.environ['DBT_PROFILES_DIR'] = str(project)
template = (root / 'checks.template.sql').read_text(encoding='utf8')
answers = {}

def record(key, value):
    global checks
    answers[key] = str(value)
    checks = template
    for name, val in answers.items():
        checks = checks.replace('@' + name + '@', val)
    (root / 'checks.sql').write_text(checks, encoding='utf8')

def sql(query):
    return subprocess.check_output(['docker','exec','-e','PGCLIENTENCODING=UTF8','pg-car-sales','psql','-XAt',
        '-v','ON_ERROR_STOP=1','-U','postgres','-d','car_sales','-c',query],
        encoding='utf8').strip()

def dbt(*args):
    subprocess.run(['dbt', *args], cwd=project, check=True)

def run(model, key, *options):
    dbt('run', '--select', model, *options)
    results = json.loads((project / 'target/run_results.json').read_text(encoding='utf8'))
    row = next(r for r in results['results'] if r['unique_id'].endswith('.'+model))
    record(key, row['adapter_response'].get('_message') or row['message'])

if sql("""select count(*) from raw.sales where sale_id='10116'
    and nullif(delivery_date,'') is null
    and not exists (select 1 from raw.payments where payment_id='259')
    and to_regclass('analytics_snapshots.sales_snapshot') is null""") != '1':
    sys.exit('Потрібен початковий стан даних без попереднього snapshot.')
dbt('deps')
dbt('debug')
dbt('seed')
dbt('run', '--select', '+fct_sales')
record('max', sql('select max(days_to_delivery) from analytics.fct_sales'))
run('brand_monthly_revenue','jan')
run('brand_monthly_revenue','apr','--vars','{"report_start_date":"2026-04-01"}')
dbt('run','--select','brand_monthly_revenue')
run('dim_date','days')
if sql("select count(distinct date_day) from analytics.dim_date where date_day between '2026-01-01' and '2026-12-31'") != '365':
    sys.exit('Перевірте календар.')
dbt('run','--select','+fct_payments','--full-refresh')
if '--apply' not in sys.argv[1:]:
    sys.exit('Зміни raw пропущено. Для повного запуску використайте --apply.')
for statement in ['INSERT INTO', 'UPDATE raw.sales']:
    start = checks.index(statement)
    if statement.startswith('UPDATE'):
        dbt('snapshot','--select','sales_snapshot')
        if sql("select count(*) from analytics_snapshots.sales_snapshot where sale_id='10116' and nullif(delivery_date,'') is null and dbt_valid_to is null") != '1':
            sys.exit('Першу версію не знайдено. UPDATE скасовано.')
    status = sql(checks[start:checks.index(';',start)+1])
    if status not in ('INSERT 0 1', 'UPDATE 1'):
        sys.exit(status)
    if statement.startswith('INSERT'):
        run('fct_payments','merge')
        if sql("select count(*) from analytics.fct_payments where payment_id=259") != '1':
            sys.exit('Платіж 259 не потрапив у модель.')
        run('fct_payments','full','--full-refresh')
dbt('snapshot','--select','sales_snapshot')
rows = sql(checks[checks.index('select sale_id,'):].split(';')[0]).splitlines()
record('versions',len(rows))
print(*rows, sep='\n')
if len(rows)!=2 or rows[0].split('|')[1] or not rows[0].split('|')[3] or rows[1].split('|')[1]!='2026-07-02' or rows[1].split('|')[3]:
    sys.exit('Перевірте історію продажу 10116.')

print('Готово. Перевірте checks.sql і car_sales/package-lock.yml.')
