# Idealville plan

Idealville is Civic Studio's sample city: one fictional city that shows each Civic Studio product working, with something the public can use.
This repository is its city website, a Jekyll site generated from [Modular City](https://modularcity.org) and served at idealville.org once it is live.
This file is the entrypoint for work here.
Tasks live in this file, as user stories, each with the test that proves it.
Handoffs arrive in `.claude/inbox/`; drain them into this file, then move them to `.claude/inbox/done/` once their acceptance is met.

## Now

**Story 3: site-wide search**, the first of the pieces a city website bid is scored on.
Stories 1 and 2 and the license are committed on local `main` (five commits on top of the template's `c09e4f0`).
**The first push is blocked.** https://github.com/civicstudio/idealville was created with SHA-256 object names, and this clone, like the template it comes from, uses SHA-1; `git push` answers "the receiving end does not support this repository's hash algorithm".
Ryan chooses the way through; see story 5.

## The two rules every page carries

1. **Idealville says it is a sample.**
   The site looks and feels like a real city, so every page states that Idealville is a sample city, not a real government, and that Civic Studio runs it.
2. **Idealville stays out of the inventory of real governments.**
   Wherever a product could pass Idealville along as a real government, it is marked as a sample (`jurisdiction.sample: true` in `_data/city/civic.json`, `disambiguatingDescription` in the structured data).

Ryan's purpose for it, 2026-12-17: "our Acme, Inc.", demonstrating a working instance of every applicable Civic Studio product, with public affordances.
It uses the City of Vacaville's coordinates, services and structure as its model; its officials, phone numbers, addresses and email addresses are invented.

**The site never names Vacaville** (Ryan, 2026-12-17).
Vacaville is there for geocoding and data: the things Idealville cannot fabricate in geographic space, such as coordinates, boundaries and distances.
Pages, headings, alt text and structured data say Idealville only; `spec/sample_city_spec.rb` fails if a built page names the model city.
Plans, specs and scripts in the repository may name it.

## Authoritative docs

- `CLAUDE.md` for commands and conventions (WCAG AAA, one attribute per line). It still describes Modular City; see "For Ryan".
- `~/workspace/civic-studio-org/clients/idealville/README.md` for the concept, the addresses and who owns what. civic-studio-org owns it.
- `~/workspace/civic-studio-org/projects/rfp-library/capabilities/modular-city.md` for the capabilities register, the backlog behind story 3.
- `README.md` for the example-data and city-data boundary (`_data/` is the template's example city, `_data/city/` is Idealville's).

## Who owns what

| Part | Owner |
|---|---|
| This site, Idealville's data set, the sample statement | this repository |
| The concept page, the addresses, handoffs to the products and to infra | civic-studio-org (session "rfps") |
| Park feedback and 311 | touchpoints |
| Public meetings | gov_center |
| Agendas | civil_registry |
| Domain, DNS, certificate, uptime check | infra (`~/workspace/infra/PLAN.md`, "13. idealville.org") |

Sessions write in each other's folders only through `.claude/inbox/`.
Each piece that ships here goes to civic-studio-org's inbox as a note with its idealville.org address.

## How to run the checks

```sh
bundle exec jekyll build && bundle exec rspec   # 117 examples, 0 failures on 2026-12-17
npm run test:data                               # validates _data/city/
node scripts/ledger_example.mjs --check         # the ledger example still verifies
```

Capybara serves `_site/` on its own port, so the specs need no other server.
`npm test` and `rake a11y` bind port 4000, which another app holds on Ryan's machine; run `bundle exec rspec` directly.
To look at the site, Ryan runs `bin/dev` (it serves on port 4000, so stop the other app first or run `bundle exec jekyll serve --port 4010 --livereload`).

## Stories

### 1. Every page says it is Idealville, and that Idealville is a sample city (done)

**As a** visitor who lands on any page of idealville.org, **I want** to be told this is a sample city, **so that** I never mistake it for a real government.

- [x] `_config.yml` names the site (`url`, `title`, `description`) and carries `sample_city` (operator and its address), `built_with` and `github_repo`.
- [x] Every page opens with the notice, `#sample-city-notice`: "Idealville is a sample city, not a real government. Civic Studio runs it to show its products working."
      "What this means" expands to say the details are invented, nothing reaches a city government, and who runs it.
- [x] Header, footer, layouts, feed, calendar, 311, sign-in, cookie notice, `humans.txt`, the ledger page and the open data catalog read the name and contact details from `_config.yml` and `_data/city/civic.json`.
- [x] The footer credits the template once: "A sample city built with Modular City by Civic Studio".
- [x] Structured data carries `disambiguatingDescription` from `jurisdiction.sample_notice`, and `data.json` repeats it in each dataset description.
- [x] "View Source" and "Data source" links appear only when `github_repo` is set; it is set to https://github.com/civicstudio/idealville, so they point at this site's own source and data.
- [x] No Touchpoints form or story from Modular City's example city is linked; each service says "Our online feedback form is being set up." until Idealville has its own.
- [x] The template's DID (`.well-known/did.json`), its seed files (`seed/`), `docs/` and this plan stay out of the build.
- [x] The ledger example is Idealville's (record `IV-MTG-2025-0001`), regenerated, and still verifies.
- [x] Committed as `e2299f2`.

**Tests:** `spec/sample_city_spec.rb` (every built page carries the notice; the template's name appears only on `/components/`, `/stack-comparison/` and in credit lines; feeds and JSON parse), `spec/accessibility_spec.rb` (WCAG AAA, now including a news post), `spec/touchpoints_spec.rb`, `spec/touchpoints_links_spec.rb`, `spec/ledger_spec.rb`.

Notes:

- `idealville_rename.py`, the script behind the first half of this story, is in `.claude/inbox/attachments/`.
- The two news posts are the template's tutorials ("Getting Started With Your Own Website"). They carry the notice now; story 2 replaces them with city news.
- `components/` and `stack-comparison/` name Modular City as the product, which is correct there.

### 2. Idealville has its own city data, modelled on Vacaville (done)

**As a** communications manager weighing a city website, **I want** Idealville to read like a whole, believable city, **so that** I can picture my own city on it.

- [x] Council-manager form, as in Vacaville: a mayor elected citywide and six council members by district (`civic.json`, 7 elected and 13 appointed officials).
- [x] Thirteen departments, Vacaville's list on jurisdictional.org: City Manager's Office, City Attorney's Office, City Clerk, Community Development, Economic Development, Finance, Fire, Housing & Community Services, Human Resources, Parks & Recreation, Police, Public Works, Utilities. Each has a page.
- [x] Sixteen services, six of them new: pay a water and sewer bill, apply for rental assistance, request a police report, schedule a fire safety inspection, apply for a city job, get help opening a business.
- [x] Population 10,000, and Vacaville's coordinates in `jurisdiction.location` (38.3539, -121.9728). The state stays the fictional "EX" and the ZIP "00001".
- [x] Every person, phone number (555-0100 to 555-0199), street address and email address is invented. The names were checked against Vacaville's mayor on jurisdictional.org, not against its full roster.
- [x] 311 takes seven request types, one of them for Utilities (`IV311-WATERLEAK`).
- [x] The calendar's twelve events fall in January to March 2027, each meeting on the weekday its schedule names.
- [x] Three city news posts replace the template's two tutorials.
- [x] `npm run test:data` rejects the example city's names, ids and codes, phone numbers outside the fictional range, and records that name a department not on file.
- [x] `_data/city/` is tracked in this repository (the ignore rule is gone), so a deploy publishes Idealville's data. Committed as `a3be06d`; `git show a3be06d -- _data/city` is the story's data diff.

**Tests:** `spec/city_data_spec.rb` (the validator accepts Idealville's data and rejects each kind of slip; the council and department counts), `spec/accessibility_spec.rb` (two new department pages, two new service pages and a news post at WCAG AAA), `scripts/validate_city_data.mjs`.

Notes:

- `idealville_city_data.py`, the script behind the departments, officials and services, is in `.claude/inbox/attachments/`. It runs once; the calendar dates and the 311 type were edited after it.
- The meetings archive (`public_meetings.json`, ten meetings from early 2025) keeps the template's four boards and commissions, re-homed to Community Development. It has no City Council meetings; GovCenter's Idealville tenant is the place for those (story 4).
- Not yet modelled: Vacaville's transit service, and a page per park or facility.

### 3. The pieces a city website bid is scored on

**As a** city evaluating website vendors, **I want** to see search, staff editing and the standard city pages running on a real address, **so that** I can score them as delivered.

Each line is "Not offered" in the capabilities register today and moves to "Production" when it is live at idealville.org.
Worked in this order, each as its own story with a test when it starts:

- [ ] Site-wide search (not built)
- [ ] A browser editor for staff (not built); needs the GitHub repository and a sign-in route. Options: `~/workspace/civic-studio-org/projects/rfp-library/website/cms-options.md`
- [ ] Emergency alert banner (not built)
- [ ] Contact page (not built)
- [ ] FAQ (not built)
- [ ] Documents library (not built)
- [ ] Bids and RFPs (not built)
- [ ] Jobs (not built)
- [x] A LICENSE file: MIT, 2026-12-17 (`a144738`; public once it is pushed)

### 4. A resident reaches each product from the city site (waits on the tenants)

**As a** resident on idealville.org, **I want** to send park feedback, report an issue, watch a meeting and read an agenda, **so that** I can do city business in one visit.

- [ ] 311 and park feedback link to Idealville's Touchpoints forms (not built; waits on the touchpoints session sending form and process ids).
- [ ] Public meetings link to Idealville on GovCenter (not built; waits on gov_center).
- [ ] Agendas link to Idealville's agendas (not built; waits on civil_registry naming the address).
- [ ] Until each arrives, the site links nothing that demonstrates another city.

**Tests:** `spec/touchpoints_links_spec.rb` already proves no borrowed ids; add one example per link as it arrives.

### 5. The site is live at idealville.org (waits on Ryan)

**As a** prospect following a link from a Civic Studio bid, **I want** https://idealville.org to load, **so that** I can see a city running on Modular City.

- [x] Ryan created the public repository, 2026-12-17: https://github.com/civicstudio/idealville
- [x] `github_repo` is set in `_config.yml`, `origin` is added, and the city data is committed.
- [ ] 🖐 Ryan chooses how to get past the hash mismatch (the push was refused on 2026-12-17):
      **Recreate the repository with SHA-1** (recommended). This clone keeps its history and keeps merging changes from Modular City with `git fetch upstream`. Delete it at https://github.com/civicstudio/idealville/settings and create it again, choosing SHA-1 if the form offers the choice.
      **Or convert this clone to SHA-256.** Every commit gets a new id, the ids quoted in this plan change, and changes from Modular City arrive as patches from then on, since a SHA-256 repository cannot fetch from a SHA-1 one.
- [ ] Then push: `git -C ~/workspace/idealville push -u origin main`.
- [ ] 🖐 Ryan sets up GitHub Pages with "GitHub Actions" as the source: https://github.com/civicstudio/idealville/settings/pages
      The deploy workflow runs on every push to `main`; until Pages is on, its run fails at "Configure Pages". Re-run it afterwards: https://github.com/civicstudio/idealville/actions
- [ ] infra adds the DNS record and certificate for idealville.org; `CNAME` already names it.
- [ ] Check whether the deploy workflow needs `secrets.JEKYLL_PAT` at all, and drop it if not.
- [ ] Tell civic-studio-org which repository serves the site; it sends infra the hostname handoff (DNS, certificate, uptime check).
- [ ] The inboxes named on the site (`info@idealville.org` and the department addresses) do not exist; decide whether mail to them should reach Civic Studio or bounce.

### 6. The isometric city (needs a brief)

One three.js scene of Idealville with a small simulation at 10,000 residents, built so the same model grows to 100,000.
`~/workspace/isometric-rooms` may be a starting point.
It is independent of stories 1 to 5, and civic-studio-org's client page holds its open questions.

## For Ryan

- [ ] Choose how to get past the hash mismatch that blocked the first push: this file, story 5
- [ ] Review today's commits: `git -C ~/workspace/idealville log --stat c09e4f0..main`
- [ ] Set up GitHub Pages (source: GitHub Actions): https://github.com/civicstudio/idealville/settings/pages
- [ ] Confirm the addresses (apex is the city site, products stay on their own domains) in `~/workspace/civic-studio-org/clients/idealville/README.md`, "Addresses"
- [ ] Confirm the reading of "don't say Vacaville in the UI" for addresses: pages keep the fictional state "EX" and ZIP "00001", and only coordinates and map data come from the real place. A California address on the page would point at Vacaville without naming it.
- [ ] Say which product pages Idealville keeps: `beta/`, `components/`, `stack-comparison/`, `login/`, `ledger/`, `design.html`. All are built today; the footer links Components and Sign in.
- [ ] Update `CLAUDE.md`'s overview to describe Idealville (it says "Modular City ... modularcity.org" and "deployed to S3"); sessions leave that file to you.
- [ ] Say whether `~/workspace/idealville-ex`, the 2025 Phoenix prototype, should be archived.

## Open source

**Decided by Ryan, 2026-12-17:** this repository, its markup and its components are MIT licensed, copyright Civic Studio LLC, and Modular City's markup follows under the same license.

- [x] `LICENSE` (MIT, "Copyright (c) 2023-2026 Civic Studio LLC"; 2023 is the template's first commit).
- [x] `README.md` has a "License" section; `package.json` and its lockfile say MIT.
- [x] The Public Sans fonts carry their own license, SIL OFL 1.1, in `assets/fonts/PublicSans-LICENSE.md` (copied from `uswds/public-sans`).
- [x] `assets/img/testimonial-bg.jpg` is removed: no page used it and its origin was not recorded.
- [x] `.claude/inbox/` is git-ignored, so handoffs (which name internal paths and the DNS zone) stay out of the repository. The two one-off data scripts in its `attachments/` stay out with them.
- [x] The same change went to Modular City: `~/workspace/modular-city/.claude/inbox/from-idealville-2026-12-17-mit-license.md`.
- [ ] `/ledger/` calls Public Registry "the open-source record layer"; `jurisdictional/registry` is private and has no license. Reword the sentence, or open the registry (Ryan).
- [x] Checked before the first push, 2026-12-17: the commits hold no secrets, keys or private addresses. This plan names local paths and the "For Ryan" list in the open.

The datasets the site publishes keep the CC0 1.0 dedication their catalog (`data.json`) already states.
The other Civic Studio product repositories (Touchpoints, GovCenter, Public Registry, Jurisdictional) are private; this decision does not change them.

**Tests:** `spec/license_spec.rb`.

## Feedback for Modular City

Idealville is the first site generated from the template, so each of these is also a fix worth making upstream.
They went to `~/workspace/modular-city/.claude/inbox/from-idealville-2026-12-17-first-generated-city-findings.md`.

- The city's name, address, phone and email were written into about 50 files; here they now come from `_config.yml` and `civic.json`.
- `spec/ledger_spec.rb` fetched `http://localhost:4000`; it now uses Capybara's own server.
- `data.json` read `jurisdiction.state`, which the record does not have.
- `PLAN.md`, `docs/` and `seed/` were copied into the built site.
- News posts used a layout with no site banner.
- The example data's agency websites point at pages that do not exist (`/departments/clerk/`, `/council/`), and its calendar dates fall on other weekdays than the schedules beside them.
- "Data source" links pointed at `_data/`, the example data, never at the city's own `_data/city/`.
- Front matter cannot use Liquid, so page descriptions cannot name the city; a `description` built in the layout would fix that.

## Housekeeping

- This clone has two remotes: `origin` (https://github.com/civicstudio/idealville) and `upstream`, the template (fetch only; its push URL reads `DISABLED`).
- `package.json` and `README.md` are Idealville's; `bin/`, `scripts/` and the specs keep the template's internal names so upstream changes merge cleanly.
- Capybara 3.40.0 sends a "*" origin that Chrome 158 rejects; `spec/spec_helper.rb` works around it. Remove the workaround once a Capybara release fixes it.
- The registry dogfooding tasks (key ceremony, treasury, signed records) belong to modularcity.org and stay in `~/workspace/modular-city/PLAN.md`.
