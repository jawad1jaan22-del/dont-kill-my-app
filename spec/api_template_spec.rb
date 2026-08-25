require_relative "spec_helper"
require "yaml"

def repo_root
  File.expand_path("..", __dir__)
end

def read_file(rel)
  File.read(File.join(repo_root, rel))
end

def frontmatter(rel)
  content = read_file(rel)
  match = content.match(/\A---\s*\n(.*?)\n---/m)
  return {} unless match
  YAML.safe_load(match[1], permitted_classes: [Symbol]) || {}
end

RSpec.describe "API templates" do
  describe "v1 JSON API (output.json)" do
    let(:root_template) { "output.json" }
    let(:v1_template) { "api/v1/output.json" }

    it "the root and api/v1 templates are byte-identical (no drift)" do
      # These two files are deliberately duplicated copies of the same API.
      # If they drift, one API version silently returns stale/incorrect data.
      expect(read_file(root_template)).to eq(read_file(v1_template))
    end

    it "both v1 templates declare a numeric limit in frontmatter" do
      [root_template, v1_template].each do |rel|
        fm = frontmatter(rel)
        expect(fm).to have_key("limit"),
          "#{rel} is missing the 'limit' frontmatter field"
        expect(fm["limit"]).to be_an(Integer),
          "#{rel} 'limit' must be an integer, got #{fm["limit"].inspect}"
        expect(fm["limit"]).to be > 0,
          "#{rel} 'limit' must be positive, got #{fm["limit"]}"
      end
    end

    it "both v1 templates sort vendors by award descending" do
      [root_template, v1_template].each do |rel|
        content = read_file(rel)
        expect(content).to include('sort: "award" | reverse'),
          "#{rel} must sort vendors by award descending to match the documented ranking"
      end
    end

    it "both v1 templates render manufacturer as a JSON array" do
      [root_template, v1_template].each do |rel|
        content = read_file(rel)
        expect(content).to include('"manufacturer": ['),
          "#{rel} must render 'manufacturer' as a JSON array for API consumers"
        expect(content).to include('{% for v in vendor.manufacturer %}'),
          "#{rel} must iterate vendor.manufacturer to build the array"
      end
    end

    it "both v1 templates absolutize image URLs in rendered solutions" do
      [root_template, v1_template].each do |rel|
        content = read_file(rel)
        expect(content).to include('src="https://dontkillmyapp.com/assets/img/'),
          "#{rel} must rewrite relative image URLs to absolute URLs in API output"
      end
    end
  end

  describe "v2 JSON API layout (_layouts/api.json)" do
    let(:layout) { "_layouts/api.json" }

    it "exists and renders manufacturer as a JSON array" do
      content = read_file(layout)
      expect(content).to include('"manufacturer": ['),
        "#{layout} must render 'manufacturer' as a JSON array"
      expect(content).to include('{% for v in page.manufacturer %}'),
        "#{layout} must iterate page.manufacturer to build the array"
    end

    it "builds the vendor URL from the first manufacturer entry" do
      content = read_file(layout)
      expect(content).to include('page.manufacturer.first'),
        "#{layout} must derive the vendor URL from page.manufacturer.first"
    end

    it "absolutizes image URLs in rendered solutions" do
      content = read_file(layout)
      expect(content).to include('src="https://dontkillmyapp.com/assets/img/'),
        "#{layout} must rewrite relative image URLs to absolute URLs in API output"
    end

    it "emits the documented per-vendor JSON fields" do
      content = read_file(layout)
      %w["name" "manufacturer" "url" "award" "position" "explanation" "user_solution" "developer_solution"].each do |field|
        expect(content).to include(field),
          "#{layout} must emit the #{field} field in v2 API JSON"
      end
    end
  end
end
