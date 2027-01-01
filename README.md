# Liquibase Projects

My Liquibase projects. 

Feel free to copy or fork this stuff. It's unlikely I'll accept pull requests as it's just my playground.

- [What is Liquibase?](#what-is-liquibase)
- [Required Software](#required-software)
- [Quickstart](#quickstart)
- [What I've Practiced](#what-ive-practiced)

## What is Liquibase?

Liquibase is a database change governance platform. If you don't know how to use Liquibase, you might want to read the [Liquibase Documentation](https://docs.liquibase.com/)

## Required Software

- [Liquibase](https://www.liquibase.com/download-community)
- [any supported database](https://www.liquibase.com/supported-databases?category=advanced,contributed,foundational)

## Quickstart

Requires Liquibase and any supported database.

1. Verify Liquibase has been installed and added to your system PATH: `liquibase --version`
1. Clone this repo: `git clone https://github.com/RKKoranteng/liquibase-projects.git`
1. Start the H2 databse: `liquibase init start-h2`
1. Run your changelog: `liquibase update`
1. Confirm that the PERSON and COMPANY tables were added.

## What I've practiced

- [x] [Changelog formats](changelog-formats/)
- [ ] Basic `update` and `status`
- [ ] Rollback with `rollback-count`
- [ ] History output with `history`
- [ ] Checksu validation error with `clear-checksums`
- [ ] Preconditions
- [ ] Contexts and labels
- [ ] Override changeset attributes with `runOnChange=true` vs `runAlways=true`