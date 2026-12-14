import json
import os
import subprocess
from pathlib import Path

root = Path(__file__).resolve().parent
project = root / 'car_sales'
os.environ['DBT_PROFILES_DIR'] = str(project)

def dbt(*args):
    subprocess.run(['dbt', *args], cwd=project, check=True)

def artifact(name):
    return json.loads((project / 'target' / name).read_text(encoding='utf8'))

dbt('debug')
dbt('seed')
dbt('run')
results = artifact('run_results.json')['results']
car = next(r for r in results if r['unique_id'] == 'model.car_sales.dim_car')
n = int(car['adapter_response']['rows_affected'])
dbt('docs', 'generate')
graph = artifact('manifest.json')
prefix = 'model.car_sales.'
children = graph['child_map'][prefix + 'stg_payments']
expected = {prefix + 'dim_car', prefix + 'dim_showroom'}
if {x for x in children if x.startswith('model.')} != expected or not expected.issubset(
        graph['parent_map'][prefix + 'fct_sales']):
    raise ValueError('Перевірте граф залежностей.')
if graph['nodes'][prefix+'stg_sales']['config']['materialized'] != 'view':
    raise ValueError('Перевірте матеріалізацію stg_sales.')
path = root / 'checks.sql'
lines = path.read_text(encoding='utf8').splitlines()
query = '\n'.join(lines[lines.index('-- Завдання 4')+1:]).split(';')[0]
winners = subprocess.check_output([
    'docker','exec','pg-car-sales','psql','-XAt','-v','ON_ERROR_STOP=1',
    '-U','postgres','-d','car_sales','-c',
    f'with totals as ({query}) select brand from totals where total_revenue = '
    '(select max(total_revenue) from totals) order by brand'
], encoding='utf8').strip().splitlines()
if not winners:
    raise ValueError('Немає даних для визначення лідера.')
lines[lines.index('-- Завдання 3.2')+1] = f'-- dim_car: [SELECT {n}] — {n} рядків.'
lines[next(i for i,x in enumerate(lines) if x.startswith('-- Найбільша'))] = (
    '-- Найбільша виручка: ' + ', '.join(winners) + '.')
path.write_text('\n'.join(lines)+'\n', encoding='utf8')
print(path.read_text(encoding='utf8'))
