require 'spec_helper'
require 'json'
require 'nokogiri'
require 'yaml'

# Story: As a visitor who lands on any page of the site, I want to be told that
# this is a sample city, so that I never mistake it for a real government.
# Reads the built site in _site/ (run `bundle exec jekyll build` first).
RSpec.describe 'Sample city notice', type: :feature do
  SITE_ROOT = File.expand_path('../_site', __dir__)
  SITE_CONFIG = YAML.load_file(File.expand_path('../_config.yml', __dir__))
  CITY = SITE_CONFIG.fetch('title')
  OPERATOR = SITE_CONFIG.fetch('sample_city').fetch('operator')
  NOTICE = "#{CITY} is a sample city, not a real government.".freeze

  # Pages about the product the site is built with, where its name belongs.
  PRODUCT_PAGES = %w[stack-comparison/index.html].freeze
  CATALOG = 'https://modularcity.org/components/'.freeze
  # The name of the template this site was generated from, in its three spellings.
  TEMPLATE_NAME = /modular[\s-]?city/i

  def built(*extensions)
    pattern = File.join(SITE_ROOT, '**', "*.{#{extensions.join(',')}}")
    Dir.glob(pattern, File::FNM_DOTMATCH).sort.map { |file| file.delete_prefix("#{SITE_ROOT}/") }
  end

  def read(path)
    File.read(File.join(SITE_ROOT, path), encoding: 'UTF-8')
  end

  def squish(text)
    text.gsub(/\s+/, ' ').strip
  end

  it 'has built pages to check' do
    expect(built('html').size).to be >= 20
    expect(built('html')).to include('index.html', 'services/pothole-report.html', '311/index.html')
  end

  it 'states on every built page that the city is a sample, and who runs it' do
    missing = built('html').reject do |path|
      notice = Nokogiri::HTML(read(path)).at_css('#sample-city-notice')
      text = notice && squish(notice.text)
      text&.include?(NOTICE) && text.include?(OPERATOR) && !text.include?('products working')
    end

    expect(missing).to be_empty, "Pages without the sample notice: #{missing.join(', ')}"
  end

  it 'keeps the notice visible, with an explanation one click away' do
    visit '/index.html'

    within('#sample-city-notice') do
      expect(page).to have_text(NOTICE)
      expect(page).to have_no_text('The details are invented')
      click_button 'What this means'
      expect(find_button('What this means')['aria-expanded']).to eq('true')
      expect(page).to have_text('The details are invented')
      expect(page).to have_text('Nothing reaches a city government')
      expect(page).to have_link(OPERATOR, href: SITE_CONFIG['sample_city']['operator_url'])
    end
    expect(page).to have_no_text('An official website of')
  end

  it 'keeps the component catalog on Modular City' do
    expect(built('html').grep(%r{(^|/)components/})).to be_empty
    local = built('html').select { |path| read(path).include?('href="/components/') }
    expect(local).to be_empty, "Pages that still link to a local catalog: #{local.join(', ')}"

    visit '/index.html'
    expect(page).to have_link('Components', href: CATALOG)
  end

  it 'names the template only on product pages and in credit lines' do
    offenders = built('html').reject { |path| PRODUCT_PAGES.include?(path) }.select do |path|
      doc = Nokogiri::HTML(read(path))
      doc.css('[data-product-credit]').each(&:remove)
      doc.to_html.match?(TEMPLATE_NAME)
    end

    expect(offenders).to be_empty, "Pages that still name the template: #{offenders.join(', ')}"
  end

  it 'names the template in no feed or data file' do
    files = built('json', 'xml', 'ics', 'txt')
    offenders = files.select { |path| read(path).match?(TEMPLATE_NAME) }

    expect(offenders).to be_empty, "Files that still name the template: #{offenders.join(', ')}"
  end

  # Decided by Ryan, 2026-12-17: the model city lends its coordinates and data,
  # and the site never names it.
  it 'names its model city on no page' do
    offenders = built('html').select { |path| Nokogiri::HTML(read(path)).to_html.match?(/vacaville/i) }

    expect(offenders).to be_empty, "Pages that name the model city: #{offenders.join(', ')}"
  end

  # .well-known/did.json in this repository is the template's own DID and key.
  # _config.yml keeps it out of the build until the city has a key of its own.
  it "publishes no other city's DID" do
    expect(File.exist?(File.join(SITE_ROOT, '.well-known', 'did.json'))).to be(false)
  end

  it 'says it is a sample in the structured data, with contact details from city data' do
    civic = JSON.parse(read('civic-data.json'))
    contact = civic.dig('jurisdiction', 'contact')
    expect(civic.dig('jurisdiction', 'sample')).to be(true)

    scripts = Nokogiri::HTML(read('index.html')).css('script[type="application/ld+json"]')
    organization = scripts.map { |script| JSON.parse(script.text) }
                          .find { |node| node['@type'] == 'GovernmentOrganization' }

    expect(organization['name']).to eq(CITY)
    expect(organization['disambiguatingDescription']).to eq(civic.dig('jurisdiction', 'sample_notice'))
    expect(organization['disambiguatingDescription']).to include('not a real government')
    expect(organization['email']).to eq(contact['email'])
    expect(organization['telephone']).to eq(contact['phone'])
    expect(organization.dig('address', 'addressLocality')).to eq(contact.dig('address', 'city'))
    expect(organization['sameAs']).to eq([SITE_CONFIG['github_repo']])
  end

  it 'keeps every JSON-LD block and JSON feed parseable' do
    built('html').each do |path|
      Nokogiri::HTML(read(path)).css('script[type="application/ld+json"]').each do |script|
        expect { JSON.parse(script.text) }.not_to raise_error, "Invalid JSON-LD on #{path}"
      end
    end
    built('json').each do |path|
      expect { JSON.parse(read(path)) }.not_to raise_error, "Invalid JSON in #{path}"
    end
  end

  it 'uses phone numbers reserved for fiction in the footer' do
    visit '/index.html'

    within('footer address') do
      expect(page).to have_link('(555) 555-0100', href: 'tel:+15555550100')
      expect(page).to have_link("info@#{URI(SITE_CONFIG['url']).host}")
    end
    expect(find('footer p[data-product-credit]')).to have_text("A sample city built with Modular City by #{OPERATOR}")
  end

  it "links to the site's own source and its own data" do
    repo = SITE_CONFIG.fetch('github_repo')
    expect(repo).to eq('https://github.com/civicstudio/idealville')
    visit '/services/pothole-report.html'

    expect(page).to have_link('View Source', href: repo)
    expect(page).to have_link('_data/city/services.json', href: "#{repo}/blob/main/_data/city/services.json")
  end
end
