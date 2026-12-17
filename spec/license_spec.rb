require 'json'

# Story: As a city that wants to run its own site on this code, I want a license
# I recognize in the repository, so that I know I may fork and adapt it.
RSpec.describe 'License' do
  REPO_ROOT = File.expand_path('..', __dir__)

  def repo_file(path)
    File.read(File.join(REPO_ROOT, path), encoding: 'UTF-8')
  end

  it 'licenses the code, markup and components under MIT, held by Civic Studio LLC' do
    license = repo_file('LICENSE')

    expect(license).to start_with("MIT License\n")
    expect(license).to match(/^Copyright \(c\) \d{4}-\d{4} Civic Studio LLC$/)
    expect(license).to include('Permission is hereby granted, free of charge')
  end

  it 'names the same license in package.json, its lockfile and the readme' do
    expect(JSON.parse(repo_file('package.json'))['license']).to eq('MIT')
    expect(JSON.parse(repo_file('package-lock.json')).dig('packages', '', 'license')).to eq('MIT')
    expect(repo_file('README.md')).to include('[MIT License](LICENSE)')
  end

  it "ships the fonts with their own license, as the Open Font License asks" do
    fonts = Dir.glob(File.join(REPO_ROOT, 'assets', 'fonts', 'PublicSans-*.woff2'))

    expect(fonts).not_to be_empty
    expect(repo_file('assets/fonts/PublicSans-LICENSE.md')).to include('SIL OPEN FONT LICENSE Version 1.1')
  end

  it 'ships no image without a known origin' do
    images = Dir.glob(File.join(REPO_ROOT, 'assets', 'img', '*')).map { |path| File.basename(path) }

    # mark.svg is the site's own placeholder seal; us-flag.svg is the public-domain U.S. flag.
    expect(images).to match_array(%w[mark.svg us-flag.svg])
  end
end
