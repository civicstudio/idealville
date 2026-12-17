require 'jekyll'

# Renders the Touchpoints includes with ids filled in, as they will be once
# Touchpoints assigns them, without building the site or calling the network.
RSpec.describe 'Touchpoints links' do
  ROOT = File.expand_path('..', __dir__)
  FORM_ID = '11111111-2222-4333-8444-555555555555'.freeze
  STORY_URL = 'https://touchpoints.app/process-models/42/stories/abc123'.freeze

  let(:site) do
    Jekyll::Site.new(Jekyll.configuration('source' => ROOT, 'quiet' => true))
  end

  def render(template, assigns)
    Liquid::Template.parse(template).render!(
      { 'site' => site.config }.merge(assigns),
      registers: { site: site }
    )
  end

  it 'links feedback to the hosted form and pre-fills the page it came from' do
    html = render(
      '{% include touchpoints_feedback.html form=form page_url=url contact_email="feedback@example.org" %}',
      'form' => { 'kind' => 'service', 'id' => FORM_ID },
      'url' => '/services/pothole-report.html'
    )

    expect(site.config['touchpoints_page_param']).to eq('page')
    expect(html).to include(
      %(href="https://touchpoints.app/touchpoints/#{FORM_ID}?page=%2Fservices%2Fpothole-report.html")
    )
    expect(html).not_to include('<iframe')
  end

  it 'links the request section to its intake form and its path-story share link' do
    html = render(
      '{% include touchpoints_request.html request=request %}',
      'request' => {
        'process' => 'public-records',
        'intake_form_id' => FORM_ID,
        'process_model_id' => '42',
        'process_story_url' => STORY_URL,
        'response_deadline_business_days' => 10
      }
    )

    expect(html).to include(%(href="https://touchpoints.app/touchpoints/#{FORM_ID}"))
    expect(html).to include(%(href="#{STORY_URL}"))
    expect(html).to include('Follow one example request through the process')
    expect(html).to include('escalated to a supervisor')
    expect(html).not_to include('being set up')
  end

  # Idealville's records live in _data/city/. The files in _data/ are the template's
  # example city, whose Touchpoints forms belong to another site.
  def records_in(dir)
    %w[services departments].flat_map do |name|
      JSON.parse(File.read(File.join(ROOT, dir, "#{name}.json")))
    end.select { |record| record['touchpoints'] }
  end

  def touchpoints_ids(record)
    request = record['touchpoints']['request'] || {}
    [
      record['touchpoints'].dig('feedback_form', 'id'),
      request['intake_form_id'],
      request['process_model_id'],
      request['process_story_url']
    ].compact
  end

  it "links no form or story that belongs to the template's example city" do
    example_ids = records_in('_data').flat_map { |record| touchpoints_ids(record) }.uniq
    expect(example_ids).not_to be_empty

    city_records = records_in('_data/city')
    expect(city_records.map { |record| record['id'] }).to include('pothole-report', 'idealville-parks-recreation')
    borrowed = city_records.select { |record| (touchpoints_ids(record) & example_ids).any? }

    expect(borrowed.map { |record| record['id'] }).to be_empty
  end

  it 'links each record to its own form and story once it has them, and says so until then' do
    records_in('_data/city').each do |record|
      form = record['touchpoints']['feedback_form']
      html = render(
        '{% include touchpoints_feedback.html form=form page_url=url contact_email="feedback@example.org" %}',
        'form' => form,
        'url' => "/services/#{record['slug']}.html"
      )
      if form['id']
        expect(form['id']).to match(/\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/), "#{record['id']} has a malformed form id"
        expect(html).to include(%(href="https://touchpoints.app/touchpoints/#{form['id']}?page=))
      else
        expect(html).to include('Our online feedback form is being set up.')
        expect(html).not_to include('/touchpoints/')
      end

      request = record['touchpoints']['request']
      next unless request

      html = render('{% include touchpoints_request.html request=request %}', 'request' => request)
      if request['intake_form_id']
        expect(html).to include(%(href="https://touchpoints.app/touchpoints/#{request['intake_form_id']}"))
        expect(html).not_to include('being set up')
      else
        expect(html).not_to include('/touchpoints/')
      end
      expect(html).to include(%(href="#{request['process_story_url']}")) if request['process_story_url']
    end
  end
end
