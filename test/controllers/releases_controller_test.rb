require 'test_helper'

class ReleasesControllerTest < ActionDispatch::IntegrationTest
  test "release notes preserve GitHub Markdown" do
    markdown = <<~MARKDOWN
      ### Package status

      | Package | Guide |
      | --- | --- |
      | ~~old-name~~ | https://example.org/guide |

      - [x] Published

      First line
      second line

      ```ruby
      puts "ready"
      ```
    MARKDOWN
    release = create(:release, body: markdown, html_url: 'https://example.org/releases/v1')
    get project_releases_path(release.project)

    assert_response :success
    assert_select 'h3#package-status a[href="#package-status"]'
    assert_select 'table td del', text: 'old-name'
    assert_select 'table td a[href="https://example.org/guide"]', text: 'https://example.org/guide'
    assert_select 'li input[type="checkbox"][checked]'
    assert_select 'p', text: /First line/ do
      assert_select 'br'
    end
    assert_select 'pre[lang="ruby"] code span'
  end
end
