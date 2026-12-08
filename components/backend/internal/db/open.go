package db

import (
	"context"
	"database/sql"
	"errors"
	"log/slog"

	"entgo.io/ent/dialect"
	entsql "entgo.io/ent/dialect/sql"

	"github.com/swissdatasciencecenter/hackagon/components/backend/ent"
)

// Open connects to the PostgreSQL database at connStr, applies the migrations
// it does not have yet, and returns an ent client on that connection pool.
func Open(ctx context.Context, connStr string, opts ...ent.Option) (*ent.Client, error) {
	pool, err := sql.Open(dialect.Postgres, connStr)
	if err != nil {
		return nil, err
	}

	results, err := Migrate(ctx, pool)
	if err != nil {
		return nil, errors.Join(err, pool.Close())
	}
	for _, r := range results {
		slog.Info(
			"applied database migration",
			"file",
			r.Source.Path,
			"duration",
			r.Duration.String(),
		)
	}

	opts = append(opts, ent.Driver(entsql.OpenDB(dialect.Postgres, pool)))

	return ent.NewClient(opts...), nil
}
