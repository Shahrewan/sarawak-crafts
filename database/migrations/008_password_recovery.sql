-- Select the existing store database. Apply once before updating PHP.
ALTER TABLE users ADD COLUMN recovery_code_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL;
