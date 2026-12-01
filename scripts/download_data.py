"""Получение закреплённого исходного CSV. Только стандартная библиотека Python."""

import hashlib
import json
from pathlib import Path
import urllib.request


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open('rb') as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    source = json.loads((root / 'data' / 'source.json').read_text(encoding='utf-8'))
    target = root / 'data' / 'raw' / 'pickup_jl.csv'
    if target.exists() and sha256(target) == source['sha256']:
        print('Исходный CSV уже на месте, SHA-256 совпадает.')
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    temporary = target.with_suffix('.csv.part')
    try:
        request = urllib.request.Request(source['download_url'], headers={'User-Agent': 'LaDe-SQL-Portfolio/1.0'})
        with urllib.request.urlopen(request, timeout=45) as response, temporary.open('wb') as out:
            while block := response.read(1024 * 1024):
                out.write(block)
        if temporary.stat().st_size != source['file_bytes'] or sha256(temporary) != source['sha256']:
            raise RuntimeError('Размер или SHA-256 отличается от проверенного источника. Файл не заменён.')
        temporary.replace(target)
    finally:
        temporary.unlink(missing_ok=True)
    print(f'Готово: {target}')


if __name__ == '__main__':
    main()
