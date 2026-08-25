require_relative "spec_helper"
require "csv"

# The award_images.csv is consumed by assets/js/main.js via Liquid:
#   addBadgeImage({{ img.parameter }}, {{ img.emptyImg }}, {{ img.fullImg }}, ...)
# Cells are intentionally wrapped in single quotes so they render as JS string
# literals. To resolve the real filename we strip surrounding whitespace and
# the delimiting single quotes.
def cell_filename(raw)
  raw.to_s.strip.sub(/\A'/, "").sub(/'\z/, "").strip
end

def award_images_rows
  path = File.expand_path("../_data/award_images.csv", __dir__)
  CSV.read(path, headers: true)
end

def assets_img_dir
  File.expand_path("../assets/img", __dir__)
end

RSpec.describe "award_images data file" do
  describe "structure" do
    it "is a valid CSV with the required headers" do
      expect(award_images_rows.headers).to eq(%w[parameter emptyImg fullImg attribution])
    end

    it "every parameter is a recognized score-icon selector" do
      valid = ["", "?0", "?1", "?2", "?3", "?4", "?5"]
      award_images_rows.each do |row|
        param = cell_filename(row["parameter"])
        expect(valid).to include(param),
          "award_images.csv has unknown parameter #{param.inspect} (expected one of #{valid.inspect})"
      end
    end
  end

  describe "referenced assets exist" do
    it "every emptyImg and fullImg file exists under assets/img/" do
      award_images_rows.each_with_index do |row, i|
        %w[emptyImg fullImg].each do |col|
          file = cell_filename(row[col])
          next if file.empty?
          expect(File.exist?(File.join(assets_img_dir, file))).to be(true),
            "row #{i + 2}: #{col} references assets/img/#{file} which does not exist"
        end
      end
    end
  end
end
