require_relative "spec_helper"
require "yaml"

def config
  YAML.safe_load(
    File.read(File.expand_path("../_config.yml", __dir__)),
    permitted_classes: [Symbol]
  )
end

RSpec.describe "Jekyll site configuration (_config.yml)" do
  describe "collections" do
    it "defines the vendors collection with output enabled" do
      expect(config["collections"]).to have_key("vendors")
      expect(config["collections"]["vendors"]["output"]).to be(true)
    end

    it "defines the api collection with output enabled" do
      expect(config["collections"]).to have_key("api")
      expect(config["collections"]["api"]["output"]).to be(true)
    end

    it "defines the vendors-content collection with output disabled" do
      expect(config["collections"]).to have_key("vendors-content")
      expect(config["collections"]["vendors-content"]["output"]).to be(false)
    end
  end

  describe "defaults" do
    it "maps _vendors to the vendor layout with a clean permalink" do
      vendor_default = config["defaults"].find do |d|
        d["scope"]["path"] == "_vendors"
      end
      expect(vendor_default).not_to be_nil, "no defaults block for _vendors"
      expect(vendor_default["values"]["layout"]).to eq("vendor")
      expect(vendor_default["values"]["permalink"]).to eq(:title)
    end

    it "maps _api to the api layout with the v2 JSON permalink" do
      api_default = config["defaults"].find do |d|
        d["scope"]["path"] == "_api"
      end
      expect(api_default).not_to be_nil, "no defaults block for _api"
      expect(api_default["values"]["layout"]).to eq("api")
      expect(api_default["values"]["permalink"]).to eq("/api/v2/:title.json")
    end
  end

  describe "site settings" do
    it "declares the production URL used by the absolutize filter" do
      expect(config["url"]).to eq("https://dontkillmyapp.com")
    end

    it "has a non-empty title" do
      expect(config["title"]).to be_a(String)
      expect(config["title"].strip).not_to be_empty
    end

    it "sets a default language" do
      expect(config["lang"]).to eq("en")
    end
  end

  describe "plugins" do
    it "includes jekyll-feed and jekyll-redirect-from" do
      plugins = config["plugins"]
      expect(plugins).to include("jekyll-feed")
      expect(plugins).to include("jekyll-redirect-from")
    end
  end
end
