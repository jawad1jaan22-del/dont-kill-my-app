require_relative "spec_helper"
require "yaml"

def vendor_slugs
  Dir.glob(File.expand_path("../_vendors/*.md", __dir__)).map { |f| File.basename(f, ".md") }.sort
end

def parse_frontmatter(path)
  content = File.read(path)
  match = content.match(/\A---\s*\n(.*?)\n---/m)
  return {} unless match
  YAML.safe_load(match[1], permitted_classes: [Symbol]) || {}
end

def badge_slugs
  Dir.glob(File.expand_path("../badge/*.svg", __dir__)).map { |f| File.basename(f, ".svg").gsub(/\d+\z/, "") }.uniq.sort
end

RSpec.describe "badge assets" do
  describe "completeness" do
    it "every vendor that has badges has the full set (plain + levels 0-5)" do
      badge_slugs.each do |slug|
        expect(File.exist?(File.expand_path("../badge/#{slug}.svg", __dir__))).to be(true),
          "badge/#{slug}.svg (plain) is missing"
        (0..5).each do |level|
          path = File.expand_path("../badge/#{slug}#{level}.svg", __dir__)
          expect(File.exist?(path)).to be(true),
            "badge/#{slug}#{level}.svg is missing — every badge set must include levels 0-5"
        end
      end
    end
  end

  describe "referential integrity" do
    it "every badge slug corresponds to a real vendor file (no orphan badges)" do
      orphans = badge_slugs - vendor_slugs
      expect(orphans).to be_empty,
        "badge slugs with no matching _vendors/*.md file: #{orphans.inspect}"
    end
  end

  describe "file format" do
    it "every badge file is well-formed SVG/XML" do
      Dir.glob(File.expand_path("../badge/*.svg", __dir__)).sort.each do |path|
        content = File.read(path)
        expect(content).to match(/\A<\?xml|<svg/i),
          "#{File.basename(path)} does not start with valid XML/SVG markup"
        expect(content).to include("<svg"),
          "#{File.basename(path)} is missing an <svg> root element"
      end
    end
  end

  # Known gap: motorola and tecno have an `award` but no badge SVGs, so the
  # shareable badge (https://dontkillmyapp.com/badge/<slug><n>.svg) 404s for
  # those vendor pages. These badges are hand-authored Inkscape SVGs with
  # embedded raster icons, so they must be created by a designer. This
  # pending assertion locks the requirement in and will flip to a real
  # failure (forcing the pending to be removed) once the badges are added.
  describe "awarded vendors have badges" do
    it "every vendor with an award has a plain badge file" do
      pending "motorola and tecno are missing badge SVGs (requires design work)"
      vendor_slugs.each do |slug|
        fm = parse_frontmatter(File.expand_path("../_vendors/#{slug}.md", __dir__))
        next unless fm.key?("award")
        expect(File.exist?(File.expand_path("../badge/#{slug}.svg", __dir__))).to be(true),
          "#{slug} has an award but no badge/#{slug}.svg"
      end
    end
  end
end
