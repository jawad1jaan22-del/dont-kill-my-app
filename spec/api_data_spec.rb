require_relative "spec_helper"
require "yaml"

def parse_frontmatter(path)
  content = File.read(path)
  match = content.match(/\A---\s*\n(.*?)\n---/m)
  return {} unless match
  YAML.safe_load(match[1], permitted_classes: [Symbol]) || {}
end

def repo_root
  File.expand_path("..", __dir__)
end

def vendor_files
  Dir.glob(File.join(repo_root, "_vendors", "*.md")).sort
end

def api_files
  Dir.glob(File.join(repo_root, "_api", "*.md")).sort
end

RSpec.describe "v2 API collection data (_api/*.md)" do
  describe "frontmatter integrity" do
    it "every API file has a non-empty name" do
      api_files.each do |path|
        fm = parse_frontmatter(path)
        expect(fm).to have_key("name"),
          "#{File.basename(path)} is missing required 'name' field"
        expect(fm["name"].to_s.strip).not_to be_empty,
          "#{File.basename(path)} 'name' must not be empty"
      end
    end

    it "every API file has a manufacturer" do
      api_files.each do |path|
        fm = parse_frontmatter(path)
        expect(fm).to have_key("manufacturer"),
          "#{File.basename(path)} is missing required 'manufacturer' field"
      end
    end

    it "award is between 0 and 5 when present" do
      api_files.each do |path|
        fm = parse_frontmatter(path)
        next unless fm.key?("award")
        award = fm["award"]
        expect(award).to be_an(Integer),
          "#{File.basename(path)} 'award' must be an integer, got #{award.inspect}"
        expect(award).to be_between(0, 5),
          "#{File.basename(path)} 'award' must be 0-5, got #{award}"
      end
    end

    it "position is a positive integer when present" do
      api_files.each do |path|
        fm = parse_frontmatter(path)
        next unless fm.key?("position")
        pos = fm["position"]
        expect(pos).to be_an(Integer),
          "#{File.basename(path)} 'position' must be an integer, got #{pos.inspect}"
        expect(pos).to be > 0,
          "#{File.basename(path)} 'position' must be positive, got #{pos}"
      end
    end
  end

  describe "vendor / API collection sync (no data drift)" do
    it "every _vendors/*.md has a matching _api/*.md file" do
      vendor_slugs = vendor_files.map { |p| File.basename(p) }
      api_slugs = api_files.map { |p| File.basename(p) }
      missing = vendor_slugs - api_slugs
      expect(missing).to be_empty,
        "vendors without a matching _api/ file (v2 API would 404): #{missing.inspect}"
    end

    it "every _api/*.md has a matching _vendors/*.md file" do
      vendor_slugs = vendor_files.map { |p| File.basename(p) }
      api_slugs = api_files.map { |p| File.basename(p) }
      orphaned = api_slugs - vendor_slugs
      expect(orphaned).to be_empty,
        "_api/ files without a matching _vendors/ file (orphaned API entries): #{orphaned.inspect}"
    end

    it "each vendor file is byte-identical to its _api counterpart" do
      vendor_files.each do |vpath|
        slug = File.basename(vpath)
        apath = File.join(repo_root, "_api", slug)
        next unless File.exist?(apath)
        expect(File.read(vpath)).to eq(File.read(apath)),
          "#{slug} differs between _vendors/ and _api/ — the v2 API would " \
          "return stale data that does not match the vendor page"
      end
    end
  end

  describe "API slugs match content directories" do
    it "every API file with an array manufacturer maps to a content directory" do
      content_dirs = Dir.glob(File.join(repo_root, "_vendors-content", "*/"))
                        .map { |d| File.basename(d) }

      api_files.each do |path|
        fm = parse_frontmatter(path)
        manufacturers = Array(fm["manufacturer"])
        matched = manufacturers.any? { |m| content_dirs.include?(m) }
        expect(matched).to be(true),
          "#{File.basename(path)} manufacturers #{manufacturers.inspect} " \
          "have no matching _vendors-content/ directory"
      end
    end
  end
end
