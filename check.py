"""Portable acceptance tests for the synthetic exercise. Python 3.9+, no packages."""
import sqlite3
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent
# Run the actual final aggregation from the Snowflake worksheet in SQLite.
QUERY = (ROOT / "01_rehearsal.sql").read_text().split("-- Fixed output.")[1]
QUERY = QUERY[QUERY.index("SELECT"):].split(";")[0]

def fixture():
    db = sqlite3.connect(":memory:")
    db.executescript("CREATE TABLE lab_exposed(hashed_email TEXT);"
                     "CREATE TABLE lab_support(hashed_email TEXT,topic TEXT);")
    # Integer strings stand in for synthetic match tokens. They never leave SQLite.
    db.executemany("INSERT INTO lab_exposed VALUES (?)", [(str(i),) for i in range(1,49)])
    db.executemany("INSERT INTO lab_support VALUES (?,?)", [
        (str(i), "coverage" if i<=24 else "billing" if i<=36 else "setup")
        for i in [*range(1,41),*range(49,53)]])
    return db

def release(db):
    for name in ("lab_exposed","lab_support"):
        n, unique = db.execute("SELECT COUNT(*), COUNT(DISTINCT hashed_email) FROM "+name).fetchone()
        if n != unique:
            raise ValueError("bad keys")
    cur = db.execute(QUERY)
    if [c[0] for c in cur.description] != ["topic","people"]:
        raise ValueError("unexpected output fields")
    return cur.fetchall()

class Tests(unittest.TestCase):
    def setUp(self):
        self.db = fixture()
        self.addCleanup(self.db.close)

    def test_reference(self):
        self.assertEqual(release(self.db), [("coverage",24),("billing",12)])

    def test_boundary(self):
        for n in (9,10,11):
            self.db.execute("DELETE FROM lab_exposed")
            self.db.executemany("INSERT INTO lab_exposed VALUES (?)",[(str(i),) for i in range(1,n+1)])
            self.assertEqual(release(self.db), [] if n<10 else [("coverage",n)])

    def test_null(self):
        self.db.execute("INSERT INTO lab_exposed VALUES (NULL)")
        with self.assertRaises(ValueError):
            release(self.db)

    def test_duplicate_at_partner(self):
        self.db.execute("INSERT INTO lab_support VALUES ('37','setup')")
        with self.assertRaises(ValueError):
            release(self.db)

    def test_no_matches(self):
        self.db.execute("DELETE FROM lab_support")
        self.assertEqual(release(self.db), [])

    def test_dcr_template_logic(self):
        # Substitute the resolved view names and join-column mapping locally.
        sql = (ROOT/"native"/"A_owner.sql").read_text().split("template: |")[1].split("$$")[0]
        for i, table in enumerate(("lab_exposed","lab_support")):
            sql = sql.replace("IDENTIFIER({{ source_table["+str(i)+"] }})", table)
        sql = sql.replace("hashed_email_b64_encoded","hashed_email")
        self.assertEqual(sorted(self.db.execute(sql)), sorted(release(self.db)))

if __name__ == "__main__":
    db = fixture()
    print("Local SQL baseline", release(db), flush=True)
    db.close()
    unittest.main(verbosity=2)
