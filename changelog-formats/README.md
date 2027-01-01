# Changelog Formats

The same database schema, deployed with each of Liquibase's built-in changelog formats.

- [Supported Formats](#supported-formats)
- [About these examples](#about-these-examples)
- [Running the Examples](#running-the-examples)
- [Limitations](#limitations)
- [Choosing a format](#choosing-a-format)

## Supported Formats

| Format       | Example                          | How changes are written           | Can include other files |
|--------------|----------------------------------|-----------------------------------|-------------------------|
| SQL `.sql`   | [changelog.sql](changelog.sql)   | Plain SQL with Liquibase comments | No                      |
| XML `.xml`   | [changelog.xml](changelog.xml)   | Liquibase change types or SQL     | Yes                     | 
| YML `.yml`   | [changelog.yml](changelog.yml)   | Liquibase change types or SQL     | Yes                     |
| JSON `.json` | [changelog.json](changelog.json) | Liquibase change types or SQL     | Yes                     |

**Liquibase change types** are built-in operations such as `createTable` and `addColumn`. Liquibase generates the SQL for them to suit the target database.

## About these examples

All four changelogs create the same schema: the tables, indexes, view, procedure and triggers in [sample-schema](../sample-schema).

- SQL formatted changelogs can't include files, so it contains a copy of those changesets in plain SQL. 
- SQL formatted changelogs don't support automatic rollback. Add a `--rollback` statement to each changeset you want to be able to undo. Without a `--rollback` line, commands such as `rollback-count` fail with an error when they reach that changeset.
- The same limit applies to raw SQL in any format. So XML, YML and JSON formatted changelogs that include SQL files will also depend on the `--rollback` lines in those files.

### Running the examples

Always run Liquibase from the root of the repo. The file paths it records depend on where
you run it, and a different path makes it treat deployed changesets as new:

```
liquibase --changelog-file=changelog-formats/changelog.yml --url=jdbc:postgresql://localhost:5432/mydb --username=myuser update-sql
```

This previews the SQL. Replace `update-sql` with `update` to deploy it, and change the extension to try another format.

## Limitations

**SQL**
- Cannot `include` other changelogs.
- Rollback must be written by hand with `--rollback`.
- Often tied to one database's syntax.
- Supports fewer precondition types than the other formats.

**XML**
- The most verbose format.
- `<`, `>` and `&` in embedded SQL must be escaped or wrapped in `CDATA`.

**YAML**
- Indentation is significant, so a misplaced space can break the file or change its meaning.

**JSON**
- Does not support comments. Use the `comment` field in a changeset, or a README.
- A missing or trailing comma makes the file invalid.

**XML, YAML and JSON**
- Raw SQL, `insert` and `dropTable` have no automatic rollback.
- Stored procedures, triggers and other database-specific features usually still need SQL.

## Choosing a format

- **SQL**: you use one database and want to see exactly what runs.
- **XML**: you target several databases, or want editor validation and autocomplete.
- **YAML**: you want the features of XML in a shorter file.
- **JSON**: the changelog is generated or read by other tools.
