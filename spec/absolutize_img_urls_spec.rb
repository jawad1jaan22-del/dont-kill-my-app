require_relative "spec_helper"

RSpec.describe Jekyll::AbsolutizeImgUrls do
  let(:filter) { Class.new { include Jekyll::AbsolutizeImgUrls }.new }

  describe "#absolutize_img_urls" do
    it "converts a single relative image URL to an absolute URL" do
      input = '<img src="/assets/img/motorola/moto_AI_battery.png">'
      result = filter.absolutize_img_urls(input)
      expect(result).to eq('<img src="https://dontkillmyapp.com/assets/img/motorola/moto_AI_battery.png">')
    end

    it "converts multiple relative image URLs in one string" do
      input = '<figure><img src="/assets/img/motorola/a.png"><img src="/assets/img/motorola/b.png"></figure>'
      result = filter.absolutize_img_urls(input)
      expect(result).to eq('<figure><img src="https://dontkillmyapp.com/assets/img/motorola/a.png"><img src="https://dontkillmyapp.com/assets/img/motorola/b.png"></figure>')
    end

    it "does not double-prefix an already-absolute URL" do
      input = '<img src="https://dontkillmyapp.com/assets/img/motorola/a.png">'
      result = filter.absolutize_img_urls(input)
      expect(result).to eq(input)
    end

    it "returns an empty string unchanged" do
      expect(filter.absolutize_img_urls("")).to eq("")
    end

    it "returns text without matching patterns unchanged" do
      input = '<p>No images here.</p>'
      expect(filter.absolutize_img_urls(input)).to eq(input)
    end

    it "does not affect URLs outside /assets/img/" do
      input = '<img src="/assets/css/style.css">'
      expect(filter.absolutize_img_urls(input)).to eq(input)
    end

    it "converts image URLs embedded inside markdown-rendered HTML" do
      input = %(<div class="img-block">\n  <figure>\n    <img src="/assets/img/motorola/moto_ai_per-app_1.png">\n  </figure>\n</div>)
      result = filter.absolutize_img_urls(input)
      expect(result).to include('src="https://dontkillmyapp.com/assets/img/motorola/moto_ai_per-app_1.png"')
      expect(result).not_to include('src="/assets/img/')
    end

    it "handles mixed absolute and relative URLs" do
      input = '<img src="/assets/img/a.png"><img src="https://dontkillmyapp.com/assets/img/b.png">'
      result = filter.absolutize_img_urls(input)
      expect(result).to eq('<img src="https://dontkillmyapp.com/assets/img/a.png"><img src="https://dontkillmyapp.com/assets/img/b.png">')
    end
  end
end
