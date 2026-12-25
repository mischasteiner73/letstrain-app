# Let’s Train

Web app to plan a training season (for example tennis): sessions on fixed days, players with
absences, and an optimizer that fills all seats for the whole season. The optimizer is the
separate `letstrain-optimizer` jar (Java, Timefold) that reads and writes YAML.

## Stack

Rails 8, Postgres, HAML, ViewComponent, Vite, Tailwind 4, React 19 (planning screen only), Minitest, Vitest.

## Setup

```
bundle install && npm install
bin/rails db:create db:migrate
bin/rails s       # Vite builds assets on demand (autoBuild)
```

## Checks (also run in CI on every push)

```
bundle exec rubocop && bin/rails test && bin/rails test:system
npm run format-check && npm run lint && npm test
```

## Theme

Colors are defined as `lt-*` tokens in `app/javascript/entrypoints/application.css`
(Clay Court: clay, court green, ball yellow).

## Optimizer

The plan is calculated by the jar in `lib/optimization/letstrain-optimizer.jar` (needs Java 21 on the server). To update it,
build the optimizer project with `mvn package` and copy `target/letstrain-optimizer-<version>-jar-with-dependencies.jar` over it.
`OPTIMIZER_JAR` overrides the path, `OPTIMIZER_TIME_LIMIT` sets the solver seconds (default 60).
