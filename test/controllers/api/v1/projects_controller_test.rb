require 'test_helper'

class Api::V1::ProjectsControllerTest < ActionDispatch::IntegrationTest
  test 'index includes funding links when some packages have no metadata' do
    project = create(:project,
      url: 'https://github.com/example/funding-project',
      last_synced_at: 1.hour.ago,
      packages: [
        { 'name' => 'missing-metadata' },
        { 'name' => 'null-metadata', 'metadata' => nil },
        { 'name' => 'empty-metadata', 'metadata' => {} },
        { 'name' => 'string-funding', 'metadata' => { 'funding' => 'https://example.com/sponsor' } },
        { 'name' => 'object-funding', 'metadata' => { 'funding' => { 'url' => 'https://example.com/donate' } } },
        { 'name' => 'array-funding', 'metadata' => { 'funding' => ['https://example.com/support'] } }
      ]
    )

    get api_v1_projects_path

    assert_response :success
    result = response.parsed_body.find { |entry| entry['id'] == project.id }
    assert_equal [
      'https://example.com/sponsor',
      'https://example.com/donate',
      'https://example.com/support'
    ], result['funding_links']
  end

  test 'show finds a project by id with a format suffix' do
    project = create(:project)

    get "/api/v1/projects/#{project.id}.json"

    assert_response :success
    assert_equal project.id, response.parsed_body['id']
  end

  test 'show does not match paths below a project' do
    project = create(:project)

    get "/api/v1/projects/#{project.id}/actionview/README.rdoc"

    assert_response :not_found
  end
end
