require_relative "spec_helper"

def repo_root
  File.expand_path("..", __dir__)
end

def read_include(name)
  File.read(File.join(repo_root, "_includes", name))
end

RSpec.describe "include templates" do
  describe "card-vendor-award.html" do
    let(:tpl) { read_include("card-vendor-award.html") }

    it "links to the vendor page via manufacturer.first (not a bare string)" do
      expect(tpl).to include("vendor.manufacturer.first"),
        "award card must use manufacturer.first for the link — a bare string " \
        "manufacturer would produce a broken href"
    end

    it "renders the vendor position and name in the heading" do
      expect(tpl).to include("vendor.position")
      expect(tpl).to include("vendor.name")
    end

    it "renders full score icons for the award count and empty icons for the remainder" do
      expect(tpl).to include("5 | minus: vendor.award")
      expect(tpl).to include("score-full")
      expect(tpl).to include("score-empty")
    end

    it "guards the score rendering on award being present and non-zero" do
      expect(tpl).to include("page.award != \"\"")
      expect(tpl).to include("page.award != 0")
    end
  end

  describe "card-vendor.html" do
    let(:tpl) { read_include("card-vendor.html") }

    it "links via vendor.url" do
      expect(tpl).to include("vendor.url")
    end

    it "renders the vendor name and subtitle" do
      expect(tpl).to include("vendor.name")
      expect(tpl).to include("vendor.subtitle")
    end
  end

  describe "card-vendor-trophy.html" do
    let(:tpl) { read_include("card-vendor-trophy.html") }

    it "links via vendor.url" do
      expect(tpl).to include("vendor.url")
    end

    it "displays the trophy icon" do
      expect(tpl).to include("trophy.svg")
    end
  end

  describe "header.html" do
    let(:tpl) { read_include("header.html") }

    it "sorts vendors by award descending for the navigation" do
      expect(tpl).to include('sort:"award"')
      expect(tpl).to include("reverse")
    end

    it "renders awarded vendors with the award indicator" do
      expect(tpl).to include("if vendor.award")
      expect(tpl).to include("vendor.award")
    end

    it "renders non-awarded vendors in a separate loop" do
      expect(tpl).to include("unless vendor.award")
    end

    it "links both groups via vendor.url" do
      expect(tpl).to include("vendor.url")
    end
  end
end
