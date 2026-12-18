# Idealville plan

Idealville is Civic Studio's sample city: one fictional city that shows each Civic Studio product working, with something the public can use.
This repository is its city website, live at https://idealville.org.
This file is the entrypoint for work here.
It stays local: it is git-ignored and not checked in (Ryan, 2026-12-17).
It lists what remains; finished work is in the git history and the specs.
Handoffs arrive in `.claude/inbox/`; drain them into this file, then move them to `.claude/inbox/done/` once their acceptance is met.

## Now

**The component catalog in Modular City**, which holds the truth on every generic component.
It is built and tested in a working copy, `~/workspace/modular-city/.claude/worktrees/component-catalog` (branch `component-catalog`, uncommitted), and waits on Ryan's review.
Here, seven city pages are built and tested but uncommitted: search, alerts, contact, questions and answers, documents, bids and jobs.

## How Idealville relates to Modular City

Ryan, 2026-12-17: Modular City holds the truth on the generic components, like classes; other sites use the patterns as instances.
Modular City is an educational toolset that shows public agencies the advantages of working in the open, with web primitives and open data standards used together.

- A component's markup, script and spec are written in Modular City first, generic: every city-specific value comes from `_config.yml` or the city's data folder.
- Idealville carries a byte-identical copy and supplies only data (`_data/city/`), configuration and content.
- These files are identical in both today: `search.json`, `search/index.html`, `assets/js/site-search.js`, `_includes/alerts.html`, `contact/index.html`, `faq/index.html`, `documents/index.html`, `bids/index.html`, `jobs/index.html`, `spec/city_pages_spec.rb`.
- A change to one of them starts in Modular City and is copied here; a need found here goes to `~/workspace/modular-city/.claude/inbox/`.
- Git cannot fetch between the two (this repository is SHA-256, Modular City is SHA-1), so changes arrive as patches: `git -C ~/workspace/modular-city format-patch <range> --stdout | git -C ~/workspace/idealville am`.

## The rules every page carries

1. **Idealville says it is a sample.**
   Every page states that Idealville is a sample city, not a real government, and that Civic Studio runs it.
2. **Idealville stays out of the inventory of real governments.**
   Wherever a product could pass Idealville along as a real government, it is marked as a sample (`jurisdiction.sample: true`, `disambiguatingDescription`).
3. **The site never names Vacaville** (Ryan, 2026-12-17).
   Vacaville is the model for coordinates, services and structure; pages, headings, alt text and structured data say Idealville only.
   Plans, specs and scripts may name it.
4. **Every person, phone number (555-0100 to 555-0199), address and email address is invented.**

`spec/sample_city_spec.rb` and `scripts/validate_city_data.mjs` enforce these.

## Authoritative docs

- `CLAUDE.md` for commands and conventions (WCAG AAA, one attribute per line). It still describes Modular City; see "For Ryan".
- `~/workspace/civic-studio-org/clients/idealville/README.md` for the concept, the addresses and who owns what.
- `~/workspace/civic-studio-org/projects/rfp-library/capabilities/modular-city.md` for the capabilities register.
- `README.md` for the example-data and city-data boundary, and the license (MIT, Civic Studio LLC).

## Who owns what

| Part | Owner |
|---|---|
| This site, Idealville's data, the sample statement | this repository |
| Generic components, their catalog and their specs | modular-city |
| The concept page, the addresses, handoffs to the products and to infra | civic-studio-org (session "rfps") |
| Park feedback and 311 | touchpoints |
| Public meetings | gov_center |
| Agendas | civil_registry |
| Domain, DNS, certificate, uptime check | infra |

Sessions write in each other's folders only through `.claude/inbox/` or a worktree.

## How to run the checks

```sh
bundle exec jekyll build && bundle exec rspec   # 151 examples, 0 failures on 2026-12-17
npm run test:data                               # validates _data/city/
node scripts/ledger_example.mjs --check         # the ledger example still verifies
```

Capybara serves `_site/` on its own port, so the specs need no other server.
`npm test` and `rake a11y` bind port 4000, which another app holds on Ryan's machine; run `bundle exec rspec` directly.
To look at the site locally, Ryan runs `bundle exec jekyll serve --port 4010 --livereload`.
A push to `main` deploys to https://idealville.org through `.github/workflows/deploy-github-pages.yml`.

## Stories

### 3. The pieces a city website bid is scored on

**As a** city evaluating website vendors, **I want** to see search, staff editing and the standard city pages running on a real address, **so that** I can score them as delivered.

Built and tested, uncommitted; each goes live with Ryan's next push:

- [ ] Site-wide search, `/search/`
- [ ] Alert banner on every page, switched on in `_data/city/alerts.json`
- [ ] Contact page and department directory, `/contact/`
- [ ] Questions and answers, `/faq/`
- [ ] Documents library, `/documents/`
- [ ] Bids and proposals, `/bids/`
- [ ] Jobs, `/jobs/`

Not built:

- [ ] A browser editor for staff. It needs a sign-in route and a choice among the options in `~/workspace/civic-studio-org/projects/rfp-library/website/cms-options.md` (Ryan).

**Tests:** `spec/city_pages_spec.rb` (every expectation comes from the city's data, so the same file proves Modular City's example city), `spec/accessibility_spec.rb` (the seven pages at WCAG AAA).

After the push: tell civic-studio-org each address is live, so the register moves the seven lines from "Not offered" to "Production".

### 4. A resident reaches each product from the city site (waits on the tenants)

**As a** resident on idealville.org, **I want** to send park feedback, report an issue, watch a meeting and read an agenda, **so that** I can do city business in one visit.

- [ ] 311 and park feedback link to Idealville's Touchpoints forms (not built; waits on the touchpoints session sending form and process ids).
- [ ] Public meetings link to Idealville on GovCenter (not built; waits on gov_center).
- [ ] Agendas link to Idealville's agendas (not built; waits on civil_registry naming the address).
- [ ] Until each arrives, the site links nothing that demonstrates another city.

**Tests:** `spec/touchpoints_links_spec.rb` proves no borrowed ids; add one example per link as it arrives.

### 5. The site is live at idealville.org

- [x] Mail to `@idealville.org` is not delivered (Ryan, 2026-12-17).
  The zone keeps no MX records, and nothing forwards to Civic Studio.
  `info@`, `purchasing@`, the department addresses and the officials' addresses stay sample data.
  The one address that receives mail is Idealville's 311 intake on Touchpoints, `idealville-311@in.touchpoints.app`, once that form is set to take it.
  The site does not print the address until the Touchpoints handoff says the form is published and taking mail.

### 6. The isometric city (needs a brief)

One three.js scene of Idealville with a small simulation at 10,000 residents, built so the same model grows to 100,000.
`~/workspace/isometric-rooms` may be a starting point.
civic-studio-org's client page holds its open questions.

### 7. Idealville's components page points at the catalog (waits on the catalog landing)

`/components/` here is the template's old six-item page.
Once Modular City's catalog is live, replace it with a link to https://modularcity.org/components/, so the catalog has one home.

## For Ryan

- [ ] Review and commit the working tree here: `git -C ~/workspace/idealville status`
- [ ] Review the component catalog: `~/workspace/modular-city/.claude/inbox/from-idealville-2026-12-17-component-catalog.md`
- [ ] Choose the staff editor: `~/workspace/civic-studio-org/projects/rfp-library/website/cms-options.md`
- [x] Decide where mail to idealville.org addresses goes.
  No MX on the apex.
  311 mail uses Touchpoints intake at `in.touchpoints.app`.
  The Touchpoints session hands off the form, the exact address and a test.
  See task 5.
- [ ] Confirm the addresses (apex is the city site, products stay on their own domains) in `~/workspace/civic-studio-org/clients/idealville/README.md`, "Addresses".
- [ ] Confirm that pages keep the fictional state "EX" and ZIP "00001", with only coordinates and map data from the real place.
- [ ] Say which product pages Idealville keeps: `beta/`, `components/`, `stack-comparison/`, `login/`, `ledger/`, `design.html`.
- [ ] Update `CLAUDE.md`'s overview to describe Idealville (it says "Modular City ... modularcity.org" and "deployed to S3"); sessions leave that file to you.
- [ ] Say whether `~/workspace/idealville-ex`, the 2025 Phoenix prototype, should be archived.
- [ ] Remove `~/workspace/idealville-sha1-backup.git` once the SHA-256 repository has proved itself.

## Housekeeping

- `main` is protected on GitHub: no force pushes and no deletion, for admins too; direct pushes stay allowed so the deploy workflow and a future staff editor can commit.
- This repository and `origin` (https://github.com/civicstudio/idealville) use SHA-256 object names. The template commit this site started from, `c09e4f0` in Modular City, is `0297e55` here.
- `/ledger/` no longer calls Public Registry "open-source": `jurisdictional/registry` is private. Modular City carries the same sentence; it is in the catalog handoff.
- Capybara 3.40.0 sends a "*" origin that Chrome 158 rejects; `spec/spec_helper.rb` works around it. Remove the workaround once a Capybara release fixes it.
- idealville.org is verified for the civicstudio organization on GitHub (2026-12-18), so no other account can claim the domain.
- DNS is infra's (`~/workspace/infra/dns/idealville/main.tf`): apex `A` and `AAAA` to GitHub Pages, `www` `CNAME`, no mail records. infra checks the site twice a day.
  Leave it that way.
  311 mail is received at `in.touchpoints.app`, which Touchpoints already has, so this decision needs no infra handoff and no new hostname.
  Send infra a handoff before any new hostname under idealville.org goes live, naming the hostname, what serves it and whether it sends email.
- Not yet modelled in the data: transit, a page per park or facility, and City Council meetings in the meetings archive (GovCenter's tenant is the place for those).
