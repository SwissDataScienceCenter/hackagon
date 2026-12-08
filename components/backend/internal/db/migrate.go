// Package db applies the versioned SQL migrations in migrations/ to the
// database.
package db

import (
	"context"
	"database/sql"
	"embed"
	"errors"
	"fmt"
	"io/fs"
	"log/slog"

	"github.com/pressly/goose/v3"
	"github.com/pressly/goose/v3/database"
	"github.com/pressly/goose/v3/lock"
)

//go:embed migrations/*.sql
var migrations embed.FS

// baselineVersion is the version of migrations/20261204153111_baseline.sql.
// If the hackagon database was already created but not the goose table, we
// consider it is at this version.
const baselineVersion int64 = 20261204153111

// baselineTable is a table of the baseline.
const baselineTable = "hackathons"

// Waiting for the migration lock: retry every second, for up to 5 minutes.
// Whoever holds it usually releases it within milliseconds, when nothing is
// pending.
const (
	lockRetrySeconds = 1
	lockRetries      = 300
)

// Migrate applies the migrations that are not in the database yet, in order,
// and returns what it applied.
//
// If the tables already exist but the goose table is not there yet, we consider
// the baseline as adopted without running it.
func Migrate(ctx context.Context, db *sql.DB) ([]*goose.MigrationResult, error) {
	results, err := migrate(ctx, db)
	if err != nil {
		err = fmt.Errorf("database migrations: %w", err)
	}

	return results, err
}

func migrate(ctx context.Context, db *sql.DB) (_ []*goose.MigrationResult, err error) {
	fsys, err := fs.Sub(migrations, "migrations")
	if err != nil {
		return nil, err
	}

	baseline, err := fs.Glob(fsys, fmt.Sprintf("%d_*.sql", baselineVersion))
	if err != nil {
		return nil, err
	}
	if len(baseline) != 1 {
		return nil, fmt.Errorf("no migration has the baseline version %d", baselineVersion)
	}

	provider, err := goose.NewProvider(
		goose.DialectPostgres, db, fsys, goose.WithAllowOutofOrder(true),
	)
	if err != nil {
		return nil, err
	}

	conn, err := db.Conn(ctx)
	if err != nil {
		return nil, err
	}
	defer func() {
		err = errors.Join(err, conn.Close())
	}()

	locker, err := lock.NewPostgresSessionLocker(
		lock.WithLockTimeout(lockRetrySeconds, lockRetries),
	)
	if err != nil {
		return nil, err
	}
	if e := locker.SessionLock(ctx, conn); e != nil {
		return nil, fmt.Errorf("lock: %w", e)
	}
	defer func() {
		e := locker.SessionUnlock(context.WithoutCancel(ctx), conn)
		if e != nil {
			err = errors.Join(err, fmt.Errorf("unlock: %w", e))
		}
	}()

	if e := adopt(ctx, db); e != nil {
		return nil, fmt.Errorf("adopt: %w", e)
	}

	return provider.Up(ctx)
}

// adopt records the baseline as applied if the database has the tables of the
// baseline but no goose version table. Otherwise it does nothing.
func adopt(ctx context.Context, db *sql.DB) (err error) {
	var hasVersionTable, hasTables bool
	err = db.QueryRowContext(ctx,
		`SELECT to_regclass($1) IS NOT NULL, to_regclass($2) IS NOT NULL`,
		goose.DefaultTablename,
		baselineTable,
	).Scan(&hasVersionTable, &hasTables)
	if err != nil {
		return err
	}
	if hasVersionTable || !hasTables {
		return nil
	}

	store, err := database.NewStore(database.DialectPostgres, goose.DefaultTablename)
	if err != nil {
		return err
	}

	tx, err := db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() {
		// After a commit, even a failed one, Rollback only reports ErrTxDone.
		if e := tx.Rollback(); !errors.Is(e, sql.ErrTxDone) {
			err = errors.Join(err, e)
		}
	}()

	if err := store.CreateVersionTable(ctx, tx); err != nil {
		return err
	}
	// Version 0 is the row goose writes when it creates the table itself.
	for _, version := range []int64{0, baselineVersion} {
		if err := store.Insert(ctx, tx, database.InsertRequest{Version: version}); err != nil {
			return err
		}
	}
	if err := tx.Commit(); err != nil {
		return err
	}

	slog.Info(
		"adopted the existing database: baseline recorded as applied, not run",
		"version",
		baselineVersion,
	)

	return nil
}
