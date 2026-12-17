require 'fileutils'
require 'json'
require 'open3'
require 'tmpdir'

# Story: As the person keeping a sample city's data, I want the validator to stop
# the template's example city and real-looking phone numbers from slipping in,
# so that the sample never borrows another city's identity.
RSpec.describe 'City data validator' do
  REPO = File.expand_path('..', __dir__)
  CITY_DATA = File.join(REPO, '_data', 'city')

  def validate(data_dir)
    Open3.capture2e(
      { 'MODULAR_CITY_DATA_DIR' => data_dir },
      'node', File.join(REPO, 'scripts', 'validate_city_data.mjs')
    )
  end

  # Runs the validator on a copy of the city data with one file changed.
  def validate_with(filename)
    Dir.mktmpdir do |dir|
      FileUtils.cp(Dir.glob(File.join(CITY_DATA, '*.json')), dir)
      path = File.join(dir, filename)
      data = JSON.parse(File.read(path))
      yield data
      File.write(path, JSON.pretty_generate(data))
      validate(dir)
    end
  end

  it "accepts the city's own data" do
    output, status = validate(CITY_DATA)

    expect(status).to be_success, output
    expect(output).to include('Validated')
  end

  it 'models the council on a mayor and six districts, with thirteen departments' do
    civic = JSON.parse(File.read(File.join(CITY_DATA, 'civic.json')))
    elected = civic['officials'].select { |official| official['type'] == 'elected' }
    districts = elected.filter_map { |official| official['title'][/District (\d)/, 1] }

    expect(civic.dig('jurisdiction', 'sample')).to be(true)
    expect(civic.dig('jurisdiction', 'population')).to eq(10_000)
    expect(elected.count { |official| official['title'] == 'Mayor' }).to eq(1)
    expect(districts.sort).to eq(%w[1 2 3 4 5 6])
    expect(civic['agencies'].count { |agency| agency['type'] == 'department' }).to eq(13)
  end

  it 'rejects a phone number outside the range reserved for fiction' do
    output, status = validate_with('departments.json') { |departments| departments.first['phone'] = '(555) 555-1000' }

    expect(status).not_to be_success
    expect(output).to include('phone (555) 555-1000 is outside')
  end

  it "rejects the example city's ids" do
    output, status = validate_with('request_types.json') { |types| types.first['service_code'] = 'MC311-POTHOLE' }

    expect(status).not_to be_success
    expect(output).to include('request_types.json: names the example city')
  end

  it 'rejects a service whose department is not on file' do
    output, status = validate_with('civic.json') { |civic| civic['services'].first['agency_id'] = 'idealville-planning' }

    expect(status).not_to be_success
    expect(output).to include('no agency idealville-planning')
  end
end
