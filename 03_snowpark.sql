-- Same session as 01. Requires CREATE PROCEDURE and access to Snowpark packages.
-- Caller's rights let the procedure access session-local objects.
CREATE TEMPORARY PROCEDURE lab_validate()
RETURNS VARCHAR
LANGUAGE PYTHON
RUNTIME_VERSION='3.11'
PACKAGES=('snowflake-snowpark-python')
HANDLER='validate'
EXECUTE AS CALLER
AS
$$
from snowflake.snowpark.functions import col, count, count_distinct, lit

def validate(session):
    left = session.table("LAB_EXPOSED")
    right = session.table("LAB_SUPPORT")
    # Only aggregate counts reach the handler. Reject duplicate or null keys.
    for frame, size in [(left, 48), (right, 44)]:
        row = frame.agg(count(lit(1)), count_distinct(col("HASHED_EMAIL"))).collect()[0]
        if tuple(row) != (size, size):
            raise ValueError("Unexpected input size, null key or duplicate person")
    released = (left.join(right, ["HASHED_EMAIL"])
                .group_by("TOPIC").agg(count(lit(1)).alias("PEOPLE"))
                .filter(col("PEOPLE") >= 10))
    result = {row["TOPIC"]: int(row["PEOPLE"]) for row in released.collect()}
    if result != {"coverage": 24, "billing": 12}:
        raise ValueError("Release differs from the approved synthetic fixture")
    return "PASS: keys unique and both released counts match"
$$;
CALL lab_validate();
-- Close the session after 01-03 to discard temporary objects.
