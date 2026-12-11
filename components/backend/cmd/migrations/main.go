// Writes the SQL migrations from the Ent schema, in goose format.
//
// Usage:
//
//	migrations diff -schema <dir> -dir <dir> -dev-url <url> <name>
//	migrations hash -dir <dir>
//
// `diff` writes a new migration with the changes between the migrations
// already in -dir and the Ent schema in -schema. It writes nothing if there
// are no changes. It needs an empty PostgreSQL database (-dev-url), because
// it runs the existing migrations there to find the current schema.
//
// `hash` updates the checksums file (atlas.sum) after a migration is edited
// by hand.
package main

import (
	"context"
	"database/sql"
	"errors"
	"flag"
	"fmt"
	"os"

	"ariga.io/atlas/sql/migrate"
	"ariga.io/atlas/sql/sqltool"
	"entgo.io/ent/dialect"
	entsql "entgo.io/ent/dialect/sql"
	"entgo.io/ent/dialect/sql/schema"
	"entgo.io/ent/entc"
	"entgo.io/ent/entc/gen"
	_ "github.com/lib/pq" // Registers the "postgres" database/sql driver.
)

const usage = `usage:
  migrations diff -schema <dir> -dir <dir> -dev-url <url> <name>
  migrations hash -dir <dir>`

func main() {
	if err := run(context.Background(), os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, "error:", err)
		os.Exit(1)
	}
}

func run(ctx context.Context, args []string) error {
	if len(args) == 0 {
		return errors.New(usage)
	}

	flags := flag.NewFlagSet(args[0], flag.ContinueOnError)
	schemaDir := flags.String("schema", "", "folder of the Ent schema")
	migrationsDir := flags.String("dir", "", "folder of the migrations")
	devURL := flags.String("dev-url", "", "URL of an empty PostgreSQL database")
	if err := flags.Parse(args[1:]); err != nil {
		return err
	}

	switch {
	case args[0] == "diff" && flags.NArg() == 1 && *schemaDir != "" && *migrationsDir != "" && *devURL != "":
		return diff(ctx, *schemaDir, *migrationsDir, *devURL, flags.Arg(0))
	case args[0] == "hash" && flags.NArg() == 0 && *migrationsDir != "":
		return hash(*migrationsDir)
	default:
		return errors.New(usage)
	}
}

// diff writes a migration named *name* for the changes in the Ent schema.
func diff(ctx context.Context, schemaDir, migrationsDir, devURL, name string) (err error) {
	graph, err := entc.LoadGraph(schemaDir, new(gen.Config))
	if err != nil {
		return fmt.Errorf("loading the Ent schema: %w", err)
	}
	tables, err := graph.Tables()
	if err != nil {
		return err
	}

	dir, err := sqltool.NewGooseDir(migrationsDir)
	if err != nil {
		return err
	}

	db, err := sql.Open("postgres", devURL)
	if err != nil {
		return err
	}
	defer func() {
		err = errors.Join(err, db.Close())
	}()

	migrator, err := schema.NewMigrate(entsql.OpenDB(dialect.Postgres, db),
		schema.WithDir(dir),
		schema.WithFormatter(sqltool.GooseFormatter),
		// Run the existing migrations on the empty database to find the
		// current schema.
		schema.WithMigrationMode(schema.ModeReplay),
		// The migrations must have all changes, so drops are needed as well.
		// Ent disables them by default so they need to be explicitly enabled.
		schema.WithDropColumn(true),
		schema.WithDropIndex(true),
		// Return migrate.ErrNoPlan when there are no changes.
		schema.WithErrNoPlan(true),
	)
	if err != nil {
		return err
	}

	// Also checks atlas.sum, and fails if a migration was edited by hand.
	err = migrator.NamedDiff(ctx, name, tables...)
	if errors.Is(err, migrate.ErrNoPlan) {
		fmt.Fprintln(os.Stderr, "No schema changes, no migration written.")

		return nil
	}

	return err
}

// hash rewrites atlas.sum from the migration files.
func hash(migrationsDir string) error {
	dir, err := sqltool.NewGooseDir(migrationsDir)
	if err != nil {
		return err
	}

	sum, err := dir.Checksum()
	if err != nil {
		return err
	}

	return migrate.WriteSumFile(dir, sum)
}
