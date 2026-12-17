# Idealville

Idealville is a sample city, not a real government.
Civic Studio runs it to show its products working: a city website, park feedback and 311, public meetings and agendas.
This repository is the city website, served at <https://idealville.org> once it is live.

It is generated from [Modular City](https://modularcity.org), a data-driven website for public agencies built on Jekyll, JSON data files, Tailwind CSS and GitHub Pages.
Its officials, phone numbers, street addresses and email addresses are invented, and every page says so.

Work is planned in [`PLAN.md`](PLAN.md).

## Run it

Prerequisites: Ruby 4.0 or newer with Bundler, and Node.js 22 with npm.
The repository's `.ruby-version` and `.node-version` files work with common version managers.

```sh
bin/setup
bin/dev
```

Visit <http://127.0.0.1:4000/>.
The development server rebuilds the site and refreshes the browser when a page or city data file changes.

## Where the city lives

- `_config.yml` names the city and says it is a sample (`sample_city`).
- `_data/city/*.json` is Idealville's data: its departments, services, officials, meetings and calendar.
- `_data/*.json` is the template's example city, kept so that changes from Modular City merge cleanly.
  `bin/setup` copies an example file only where the city has none, and never overwrites city data.

Change a service name in `_data/city/services.json`, save, and the services index and that service's page follow.
Run `npm run test:data` at any time for a quick JSON and relationship check.

## Commands

```sh
bin/setup                 # Copy missing data, install dependencies, build CSS
bin/setup --data-only     # Copy missing example data without installing packages
bin/dev                   # Validate data and run Jekyll with LiveReload
npm run test:data         # Validate the required JSON files and service IDs
bundle exec jekyll build && bundle exec rspec   # Build, then run the page, sample-notice and WCAG AAA specs
```

The specs serve the built site themselves, on their own port.
`npm test` runs the same checks behind a server on port 4000.

The generated site is written to `_site/` and is deployed from `main` by the GitHub Pages workflow.

## License

Idealville's code, markup and components are open source under the [MIT License](LICENSE), copyright Civic Studio LLC.
Fork it, adapt it, and run your own city on it.

- The Public Sans typeface in `assets/fonts/` is licensed under the SIL Open Font License 1.1; its text is in [`assets/fonts/PublicSans-LICENSE.md`](assets/fonts/PublicSans-LICENSE.md).
- The datasets the site publishes carry the Creative Commons CC0 1.0 dedication named in their catalog, `data.json`.
- Idealville is fictional: its officials, phone numbers and addresses belong to no real person or office.
