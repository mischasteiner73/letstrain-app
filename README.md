# Let’s Train

Web app to plan a training season (for example tennis): sessions on fixed days, players with
absences, and an optimizer that fills all seats for the whole season. The optimizer is the
separate `letstrain-optimizer` jar (Java, Timefold) that reads and writes YAML.

## Features

- **Public landing page** (German and English) with imprint and privacy pages. Logged-in users go to their team.
- **Teams and members:** a user can own several teams and invite members by mail. Admins manage the team, members see only what concerns them.
- **Seasons and trainings:** a season has training sessions (single or repeating). A season is locked while it is planned and released once the plan is final.
- **Blocked dates (Sperrdaten):** members block days on which they cannot play.
- **Season plan:** the optimizer fills all seats. Admins can edit every seat by hand, see which seats were assigned by hand, and have the plan checked against the rules at any time.
- **Rules:** each team switches rules on or off and sets their type (hard or soft), penalty points and tolerance. A new team gets all rules.
  - `personUnavailable`, `personNotDoubleBooked`, `seatsPerPerson`, `playWithEverybody`, `spreadOverSeason`
  - The rule definitions live in `db/seeds/optimization_rules.rb`. A new rule needs a migration that gives existing teams the rule.
- **Statistics:** admins see how often each pair of members plays together (matrix and per member).
- **Change requests:** members swap or hand over trainings; the other side accepts or rejects.

## Roles

Admins (owner and admin members) see the optimization panel, the trainings list, the statistics and the rules.
Plain members see the released plan, their own trainings, blocked dates and change requests.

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

## Deployment

Ansible, from `server/` (provisioning and deploy):

```
./app_provision.sh   # first setup of the server
./app_deploy.sh      # deploy a new version
```

Both need `.vault_pass`. Secrets live in `config/credentials/production.yml.enc`. Mail is sent through Mailgun.

SSH to the server (as the app user):

```
ssh letstrain@letstrain.mischasteiner.ch
```

## Optimizer

The plan is calculated by the jar in `lib/optimization/letstrain-optimizer.jar` (needs Java 21 on the server). The jar is
tracked in git and reaches the server with a normal deploy. To release a new optimizer version:

1. Build the optimizer project with `mvn package`.
2. Copy `target/letstrain-optimizer-<version>-jar-with-dependencies.jar` over `lib/optimization/letstrain-optimizer.jar`.
3. Commit and push the jar, then run `./app_deploy.sh`.

`OPTIMIZER_JAR` overrides the path, `OPTIMIZER_TIME_LIMIT` sets the solver seconds (default 60).
