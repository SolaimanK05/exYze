import os
from decimal import Decimal
from pathlib import Path

import psycopg
import pytest

SEED = Path(__file__).resolve().parents[1] / "seed" / "catalog_item.sql"
MODELS = Path(__file__).resolve().parents[2] / "frontend" / "public"

INSERT = """
    INSERT INTO catalog_item (code, name, category, width_m, depth_m, height_m, model_path)
    VALUES (%s, %s, %s, %s, %s, %s, %s)
"""
GOOD = ("test_stool", "Stool", "other", 0.40, 0.40, 0.45, "models/test_stool.glb")


@pytest.fixture
def db():
    dsn = os.getenv("EXYZE_TEST_DB_DSN")
    if not dsn:
        pytest.skip("Set EXYZE_TEST_DB_DSN to a disposable database with the schema under test")
    with psycopg.connect(dsn) as connection:
        try:
            yield connection
        finally:
            connection.rollback()


@pytest.fixture
def seeded(db):
    db.execute(SEED.read_text(encoding="utf-8"))
    return db


def rejected(db, row):
    with pytest.raises(psycopg.Error) as err, db.transaction():
        db.execute(INSERT, row)
    return err.value.sqlstate


def test_seed_loads_all_25_items(seeded):
    counts = dict(seeded.execute(
        "SELECT category, count(*) FROM catalog_item GROUP BY category"
    ).fetchall())
    assert counts == {"bedroom": 4, "living": 5, "kitchen": 4, "bathroom": 4, "dining": 2, "other": 6}


def test_seed_can_run_twice_without_new_rows(seeded):
    before = seeded.execute("SELECT code, item_id FROM catalog_item ORDER BY code").fetchall()
    seeded.execute("UPDATE catalog_item SET width_m = 9.99 WHERE code = 'sofa_3'")
    seeded.execute(SEED.read_text(encoding="utf-8"))
    after = seeded.execute("SELECT code, item_id FROM catalog_item ORDER BY code").fetchall()
    assert after == before
    width = seeded.execute("SELECT width_m FROM catalog_item WHERE code = 'sofa_3'").fetchone()[0]
    assert width == Decimal("1.71")


def test_every_seeded_model_file_exists(seeded):
    paths = [p for (p,) in seeded.execute("SELECT model_path FROM catalog_item").fetchall()]
    missing = [p for p in paths if not (MODELS / p).is_file()]
    assert missing == []


def test_valid_item_is_accepted(db):
    db.execute(INSERT, GOOD)
    assert db.execute("SELECT count(*) FROM catalog_item WHERE code = 'test_stool'").fetchone()[0] == 1


@pytest.mark.parametrize(("change", "sqlstate"), [
    ({3: 0}, "23514"),                          # zero width
    ({4: -0.5}, "23514"),                       # negative depth
    ({5: 0}, "23514"),                          # zero height
    ({2: "garage"}, "23514"),                   # unknown category
    ({0: "Test Stool"}, "23514"),               # code with capitals and a space
    ({1: "  "}, "23514"),                       # blank name
    ({6: "stool.glb"}, "23514"),                # model outside models/
    ({6: "models/stool.obj"}, "23514"),         # not a .glb
    ({1: None}, "23502"),
    ({6: None}, "23502"),
])
def test_invalid_items_are_rejected(db, change, sqlstate):
    row = list(GOOD)
    for index, value in change.items():
        row[index] = value
    assert rejected(db, row) == sqlstate


def test_duplicate_code_is_rejected(db):
    db.execute(INSERT, GOOD)
    assert rejected(db, GOOD) == "23505"


def test_item_id_is_generated(db):
    with pytest.raises(psycopg.Error) as err, db.transaction():
        db.execute(
            "INSERT INTO catalog_item (item_id, code, name, category, width_m, depth_m, height_m, model_path)"
            " VALUES (1, 'x', 'X', 'other', 1, 1, 1, 'models/x.glb')"
        )
    assert err.value.sqlstate == "428C9"
