"""Extend the opportunity category constraint in an existing SQLite database."""

import argparse
from pathlib import Path
import re
import sqlite3


CATEGORY_CHECK = re.compile(r"(CHECK\s*\(\s*category\s+IN\s*\()((?:\s*'\w+'\s*,)*\s*'\w+'\s*)(\)\s*\))", re.IGNORECASE)
TABLE_NAME = re.compile(r'^CREATE TABLE\s+(?:IF NOT EXISTS\s+)?(?:"oh_opportunities"|oh_opportunities)(?=\s*\()', re.IGNORECASE)


def upgrade(connection):
    # Existing views can keep referencing the original name during the table swap.
    legacy_mode = connection.execute('PRAGMA legacy_alter_table').fetchone()[0]
    foreign_keys = connection.execute('PRAGMA foreign_keys').fetchone()[0]
    connection.execute('PRAGMA legacy_alter_table = ON')
    connection.execute('PRAGMA foreign_keys = OFF')
    try:
        with connection:
            connection.execute('BEGIN IMMEDIATE')
            row = connection.execute("SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'oh_opportunities'").fetchone()
            category = CATEGORY_CHECK.search(row[0]) if row else None
            if not category:
                raise ValueError('Expected a category constraint on oh_opportunities')
            if "'freelance'" in category[2].lower():
                return False

            schema = CATEGORY_CHECK.sub(r"\g<1>\g<2>,'freelance'\g<3>", row[0], count=1)
            schema, renamed = TABLE_NAME.subn('CREATE TABLE new_oh_opportunities', schema, count=1)
            if not renamed:
                raise ValueError('Unrecognized opportunity table declaration')
            dependent_sql = connection.execute('''
                SELECT sql FROM sqlite_master
                WHERE tbl_name = 'oh_opportunities' AND type IN ('index', 'trigger') AND sql IS NOT NULL
            ''').fetchall()
            columns = ', '.join('"' + column[1].replace('"', '""') + '"'
                                for column in connection.execute('PRAGMA table_xinfo(oh_opportunities)') if column[6] == 0)
            connection.execute(schema)
            connection.execute(f'INSERT INTO new_oh_opportunities ({columns}) SELECT {columns} FROM oh_opportunities')
            connection.execute('DROP TABLE oh_opportunities')
            connection.execute('ALTER TABLE new_oh_opportunities RENAME TO oh_opportunities')
            for (statement,) in dependent_sql:
                connection.execute(statement)
            if connection.execute('PRAGMA foreign_key_check').fetchone():
                raise ValueError('Foreign key check failed. The migration was rolled back.')
            return True
    finally:
        connection.execute(f'PRAGMA legacy_alter_table = {legacy_mode}')
        connection.execute(f'PRAGMA foreign_keys = {foreign_keys}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('database', type=Path)
    args = parser.parse_args()
    with sqlite3.connect(args.database.resolve().as_uri() + '?mode=rw', uri=True) as database:
        print('Freelance category added.' if upgrade(database) else 'Freelance category already present.')
