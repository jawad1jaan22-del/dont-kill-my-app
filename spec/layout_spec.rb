require_relative "spec_helper"

def repo_root
  File.expand_path("..", __dir__)
end

def read_layout(name)
  File.read(File.join(repo_root, "_layouts", name))
end

RSpec.describe "site layouts" do
  describe "homepage (home.html)" do
    let(:layout) { read_layout("home.html") }

    it "deduplicates vendors by name before rendering" do
      expect(layout).to include("uniqTitles"),
        "homepage must deduplicate vendors by name to avoid duplicate cards"
      expect(layout).to include("map: 'name' | uniq")
    end

    it "sorts unique vendors by position" do
      expect(layout).to include('sort:"position"'),
        "homepage must sort vendors by position for consistent ordering"
    end

    it "renders awarded vendors (award > 0) with the award card template" do
      expect(layout).to include("vendor.award > 0")
      expect(layout).to include("card-vendor-award.html")
    end

    it "renders trophy vendors (award == 0) with the trophy card template" do
      expect(layout).to include("vendor.award == 0")
      expect(layout).to include("card-vendor-trophy.html")
    end

    it "renders non-awarded vendors (no award) with the plain card template" do
      expect(layout).to include("unless vendor.award")
      expect(layout).to include("card-vendor.html")
    end

    it "guards the entire cardholder block on vendors existing" do
      expect(layout).to include("site.vendors.size > 0"),
        "homepage must guard on vendors existing to avoid empty rendering errors"
    end
  end

  describe "vendor page (vendor.html)" do
    let(:layout) { read_layout("vendor.html") }

    it "matches content files by iterating site.vendors-content against page.manufacturer" do
      expect(layout).to include("site.vendors-content")
      expect(layout).to include("page.manufacturer")
      expect(layout).to include("vendor.manufacturer")
    end

    it "extracts the content filename to route to explanation/user/dev/links" do
      expect(layout).to include('split: "/" | last | split: "." | first')
      %w[explanation user dev links].each do |section|
        expect(layout).to include("\"#{section}\""),
          "vendor layout must handle the '#{section}' content file"
      end
    end

    it "breaks after the first manufacturer match to avoid overwriting content" do
      expect(layout).to include("{% break %}"),
        "vendor layout must break after first match so content is not overwritten by later vendors"
    end

    it "conditionally shows the explanation section only when content exists" do
      expect(layout).to include("if explanation_content and explanation_content != \"\"")
    end

    it "conditionally shows the user-solution section only when content exists" do
      expect(layout).to include("if user_content and user_content != \"\"")
    end

    it "conditionally shows the developer-solution section only when content exists" do
      expect(layout).to include("if dev_content and dev_content != \"\"")
    end

    it "conditionally shows the badge section only when an award is present" do
      expect(layout).to include("if page.award and page.award != \"\"")
    end

    it "renders score icons for awards > 0 and a trophy for award == 0" do
      expect(layout).to include("if page.award != 0")
      expect(layout).to include("5 | minus: page.award")
      expect(layout).to include("trophy.svg")
    end

    it "includes the head and header includes" do
      expect(layout).to include("include head.html")
      expect(layout).to include("include header.html")
    end

    it "includes the footer include" do
      expect(layout).to include("include footer.html")
    end
  end
end
