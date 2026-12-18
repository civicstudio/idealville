require 'spec_helper'
require 'date'
require 'json'
require 'nokogiri'
require 'yaml'

# The pages a city website is asked for by name: search, alerts, contact,
# questions and answers, documents, bids and jobs.
# Every expectation comes from the city's own data, so the same spec proves
# the example city and any city generated from it.
# Reads the built site in _site/ (run `bundle exec jekyll build` first).
RSpec.describe 'City pages', type: :feature do
  CITY_ROOT = File.expand_path('..', __dir__)
  CITY_BUILT = File.join(CITY_ROOT, '_site')
  CITY_CONFIG = YAML.safe_load(File.read(File.join(CITY_ROOT, '_config.yml')))
  CITY_DATA = File.join(CITY_ROOT, CITY_CONFIG.fetch('data_dir', '_data'))

  def data(name)
    JSON.parse(File.read(File.join(CITY_DATA, "#{name}.json")))
  end

  def built?(address)
    path = File.join(CITY_BUILT, address.sub(/[?#].*/, ''))
    File.file?(path) || File.file?("#{path}.html") || File.file?(File.join(path, 'index.html'))
  end

  def long_date(iso)
    Date.iso8601(iso).strftime('%B %-d, %Y')
  end

  def department_ids
    data('departments').map { |department| department['id'] }
  end

  let(:city) { CITY_CONFIG.fetch('title') }

  # Story: As a resident who does not know which department handles my problem,
  # I want to search the whole site, so that I land on the right page.
  describe 'site-wide search' do
    it 'finds a service, a 311 request type and a question by their own words' do
      service = data('services').first
      request_type = data('request_types').first
      faq = data('faqs').first

      visit "/search/index.html?q=#{URI.encode_www_form_component(service['name'])}"
      expect(page).to have_css('[data-search-status]', text: /\d+ results? for/)
      expect(page).to have_css("[data-search-results] a[href='/services/#{service['slug']}']", text: service['name'])

      fill_in 'What are you looking for?', with: request_type['service_name']
      click_button 'Search'
      expect(page).to have_css("[data-search-results] a[href='/311/']", text: request_type['service_name'])

      fill_in 'What are you looking for?', with: faq['question']
      click_button 'Search'
      expect(page).to have_css("[data-search-results] a[href='/faq/##{faq['id']}']", text: faq['question'])
    end

    it 'prompts before a search and says so when nothing matches' do
      visit '/search/index.html'
      expect(page).to have_css('[data-search-status]', text: 'Type a word or two')

      fill_in 'What are you looking for?', with: 'zeppelin'
      click_button 'Search'
      expect(page).to have_css('[data-search-status]', text: 'No results for “zeppelin”')
      expect(page).to have_no_css('[data-search-results] li')
    end

    it 'is one click from every page, and its index points only at pages that exist' do
      visit "/services/#{data('services').first['slug']}.html"
      expect(page).to have_link('Search', href: '/search/')

      index = JSON.parse(File.read(File.join(CITY_BUILT, 'search.json')))
      expect(index.size).to be >= data('services').size + data('departments').size + data('faqs').size
      missing = index.map { |entry| entry['url'] }.uniq.reject { |url| built?(url) }
      expect(missing).to be_empty, "Search results that lead nowhere: #{missing.join(', ')}"
    end
  end

  # Story: As a resident, I want urgent news at the top of whatever page I am on,
  # so that I do not miss a closure or an emergency.
  describe 'site-wide alerts' do
    let(:today) { Date.today.iso8601 }
    let(:current) do
      data('alerts').select { |alert| alert['active'] && alert['starts'] <= today && alert['expires'] >= today }
    end

    it 'shows each current alert on every page, and no alert that is switched off' do
      expect(data('alerts').reject { |alert| alert['active'] }).not_to be_empty
      Dir.glob(File.join(CITY_BUILT, '**', '*.html')).sort.each do |file|
        shown = Nokogiri::HTML(File.read(file)).css('[data-site-alert]').map { |alert| alert['data-site-alert'] }
        expect(shown).to match_array(current.map { |alert| alert['id'] }), "Alerts on #{file.delete_prefix(CITY_BUILT)}"
      end
    end

    it 'puts the alert above the page header, with its link' do
      skip 'No alert is current today' if current.empty?
      visit '/index.html'

      alert = current.first
      banner = find("[data-site-alert='#{alert['id']}']")
      expect(banner).to have_text(alert['title'])
      expect(banner).to have_link(alert.dig('link', 'text'), href: alert.dig('link', 'url'))
      expect(page).to have_css('[data-site-alert] ~ header')
    end
  end

  # Story: As a resident, I want one page with the city's phone, address and hours,
  # so that I can reach a person.
  describe 'contact page' do
    it 'gives City Hall and every department a phone number and an email address' do
      contact = data('civic').dig('jurisdiction', 'contact')
      visit '/contact/index.html'

      expect(page).to have_css('h1', text: "Contact #{city}")
      expect(page).to have_link(contact['phone'], href: "tel:+1#{contact['phone'].gsub(/\D/, '')}")
      expect(page).to have_link(contact['email'], href: "mailto:#{contact['email']}")
      expect(page).to have_text(contact.dig('address', 'street'))
      data('departments').each do |department|
        row = find("tr[data-department='#{department['id']}']")
        expect(row).to have_link(department['name'], href: "/departments/#{department['slug']}")
        expect(row).to have_link(department['phone'])
        expect(row).to have_link(department['email'], href: "mailto:#{department['email']}")
      end
      expect(page).to have_text('If someone is in danger, call 911.')
    end

    it 'is linked from the footer of every page' do
      visit '/services.html'
      expect(page).to have_css("footer a[href='/contact/']", text: 'Contact the city')
    end
  end

  # Story: As a resident with a common question, I want the answer and the page
  # that gets it done, so that I do not need to call.
  describe 'questions and answers' do
    it 'answers each question and links to a page that exists' do
      visit '/faq/index.html'

      data('faqs').each do |faq|
        entry = find("##{faq['id']}")
        expect(entry).to have_css('dt', text: faq['question'])
        expect(entry).to have_link(faq.dig('link', 'text'), href: faq.dig('link', 'url'))
        expect(built?(faq.dig('link', 'url'))).to be(true), "#{faq['id']} links to #{faq.dig('link', 'url')}, which is not built"
      end
      expect(all('[data-faq]').size).to eq(data('faqs').size)
    end

    it 'offers the same answers as structured data' do
      doc = Nokogiri::HTML(File.read(File.join(CITY_BUILT, 'faq', 'index.html')))
      faq_page = doc.css('script[type="application/ld+json"]').map { |script| JSON.parse(script.text) }
                    .find { |node| node['@type'] == 'FAQPage' }

      expect(faq_page['mainEntity'].map { |question| question['name'] })
        .to eq(data('faqs').map { |faq| faq['question'] })
    end
  end

  # Story: As a resident or reporter, I want the city's documents in one place,
  # so that I can read a budget or a plan without filing a request.
  describe 'documents library' do
    it 'lists every document newest first, and every link opens a file' do
      visit '/documents/index.html'

      documents = data('documents')
      expect(all('[data-document]').map { |item| item[:id] })
        .to eq(documents.sort_by { |document| document['date'] }.reverse.map { |document| document['id'] })
      documents.each do |document|
        expect(page).to have_link(document['title'], href: document['url'])
        expect(File.file?(File.join(CITY_BUILT, document['url']))).to be(true), "#{document['url']} is not in the build"
        expect(department_ids).to include(document['department_id'])
      end
    end
  end

  # Story: As a vendor, I want to see what the city is buying and when responses
  # are due, so that I can decide whether to respond.
  describe 'bids and proposals' do
    it 'separates what is open from what is closed, with due dates, contacts and awards' do
      visit '/bids/index.html'

      bids = data('bids')
      open_bids = bids.select { |bid| bid['status'] == 'open' }
      expect(open_bids).not_to be_empty
      within('section[aria-labelledby="bids-open-heading"]') do
        expect(all('li[data-bid-status]').map { |item| item[:id] }).to match_array(open_bids.map { |bid| bid['id'] })
        open_bids.each do |bid|
          expect(find("##{bid['id']}")).to have_text(/Due:\s+#{Regexp.escape(long_date(bid['due']))}/)
        end
      end
      bids.each do |bid|
        entry = find("##{bid['id']}")
        expect(entry).to have_link(bid['contact_email'], href: "mailto:#{bid['contact_email']}")
        expect(department_ids).to include(bid['department_id'])
        if bid['awarded_amount']
          expect(entry).to have_text("Awarded, #{bid['awarded_amount']} on #{long_date(bid['awarded_on'])}")
        end
        next unless bid['document_url']

        expect(File.file?(File.join(CITY_BUILT, bid['document_url']))).to be(true), "#{bid['document_url']} is not in the build"
      end
    end
  end

  # Story: As a job seeker, I want each open position's pay and closing date,
  # so that I can decide whether to apply.
  describe 'jobs' do
    it 'lists each position with its department, pay and closing date' do
      visit '/jobs/index.html'

      data('jobs').each do |job|
        posting = find("##{job['id']}")
        expect(posting).to have_css('h2', text: job['title'])
        expect(posting).to have_text(job['salary'])
        expect(posting).to have_text(long_date(job['closes']))
        expect(department_ids).to include(job['department_id'])
      end
    end

    it 'says the positions are samples when the city is a sample city' do
      visit '/jobs/index.html'

      if CITY_CONFIG['sample_city']
        expect(page).to have_text("#{city} is a sample city, so these positions show how a posting reads and cannot be applied for.")
      else
        expect(page).to have_no_text('sample city')
      end
    end
  end
end
