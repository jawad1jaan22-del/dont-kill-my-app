require_relative "spec_helper"
require 'yaml'

def parse_frontmatter(path)
  content = File.read(path)
  match = content.match(/\A---\s*\n(.*?)\n---/m)
  return {} unless match
  YAML.safe_load(match[1], permitted_classes: [Symbol]) || {}
end

def vendor_files
  Dir.glob(File.expand_path("../_vendors/*.md", __dir__)).sort
end

def vendor_content_dirs
  Dir.glob(File.expand_path("../_vendors-content/*/", __dir__)).sort
end

RSpec.describe "vendor data integrity" do
  describe "vendor frontmatter (_vendors/*.md)" do
    it "every vendor file has a name" do
      vendor_files.each do |path|
        fm = parse_frontmatter(path)
        expect(fm).to have_key("name"),
          "#{File.basename(path)} is missing required 'name' field"
        expect(fm["name"]).to be_a(String),
          "#{File.basename(path)} 'name' must be a string"
        expect(fm["name"].strip).not_to be_empty,
          "#{File.basename(path)} 'name' must not be empty"
      end
    end

    it "every vendor file has a manufacturer" do
      vendor_files.each do |path|
        fm = parse_frontmatter(path)
        expect(fm).to have_key("manufacturer"),
          "#{File.basename(path)} is missing required 'manufacturer' field"
      end
    end

    it "award is between 0 and 5 when present" do
      vendor_files.each do |path|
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
      vendor_files.each do |path|
        fm = parse_frontmatter(path)
        next unless fm.key?("position")
        pos = fm["position"]
        expect(pos).to be_an(Integer),
          "#{File.basename(path)} 'position' must be an integer, got #{pos.inspect}"
        expect(pos).to be > 0,
          "#{File.basename(path)} 'position' must be positive, got #{pos}"
      end
    end

    it "every vendor with a positive award has a position (homepage ordering)" do
      vendor_files.each do |path|
        fm = parse_frontmatter(path)
        next unless fm.key?("award") && fm["award"] > 0
        expect(fm).to have_key("position"),
          "#{File.basename(path)} has award #{fm["award"]} but no 'position' — awarded vendors must be orderable on the homepage"
      end
    end
  end

  describe "manufacturer type (API safety)" do
    # The v2 API layout (_layouts/api.json) derives the vendor URL from
    # `page.manufacturer.first` and the v1/v2 templates iterate
    # `vendor.manufacturer`. A bare string (instead of a YAML array) makes
    # `.first` return nil → a broken "/"" URL in the API JSON.
    it "manufacturer is always an array so API rendering stays correct" do
      pending "general.md declares 'manufacturer: general' as a bare string, breaking its v2 API url"
      vendor_files.each do |path|
        fm = parse_frontmatter(path)
        expect(fm["manufacturer"]).to be_an(Array),
          "#{File.basename(path)} 'manufacturer' must be an array, got #{fm["manufacturer"].class}"
      end
    end

    it "vendor slugs (filenames) are unique" do
      slugs = vendor_files.map { |p| File.basename(p, ".md") }
      expect(slugs.size).to eq(slugs.uniq.size),
        "duplicate vendor slugs detected: #{slugs.group_by { |s| s }.select { |_, v| v.size > 1 }.keys.inspect}"
    end
  end

  describe "vendor to content directory mapping" do
    it "at least one manufacturer per vendor file has a content directory" do
      content_dir_names = vendor_content_dirs.map { |d| File.basename(d) }

      vendor_files.each do |path|
        fm = parse_frontmatter(path)
        manufacturers = Array(fm["manufacturer"])
        matched = manufacturers.any? { |m| content_dir_names.include?(m) }
        expect(matched).to be(true),
          "#{File.basename(path)} manufacturers #{manufacturers.inspect} have no matching _vendors-content/ directory"
      end
    end

    it "every content directory has explanation.md, user.md, and dev.md" do
      required = %w[explanation.md user.md dev.md]
      vendor_content_dirs.each do |dir|
        required.each do |file|
          expect(File.exist?(File.join(dir, file))).to be(true),
            "#{File.basename(dir)}/ is missing required file #{file}"
        end
      end
    end
  end

  describe "vendor content file frontmatter" do
    it "every content file has a manufacturer field matching its directory" do
      vendor_content_dirs.each do |dir|
        dir_name = File.basename(dir)
        Dir.glob(File.join(dir, "*.md")).each do |file|
          fm = parse_frontmatter(file)
          next if fm.empty?
          file_manufacturers = Array(fm["manufacturer"]).compact
          next if file_manufacturers.empty?
          expect(file_manufacturers).to include(dir_name),
            "#{dir_name}/#{File.basename(file)} manufacturer #{file_manufacturers.inspect} does not match directory #{dir_name}"
        end
      end
    end
  end
end
