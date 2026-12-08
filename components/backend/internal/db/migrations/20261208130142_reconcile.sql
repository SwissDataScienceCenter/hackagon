-- +goose Up
-- Left over from the plain index on hackathons.name, replaced by
-- hackathons_name_key; auto-migrate never dropped it.
DROP INDEX IF EXISTS "hackathon_name";

-- +goose Down
-- Nothing: the index is not part of the schema.
