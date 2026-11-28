class Vastlint < Formula
  desc "VAST XML validator — checks ad tags against IAB VAST 2.0 through 4.4"
  homepage "https://vastlint.org"
  license "Apache-2.0"
  version "0.19.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.0/vastlint-macos-aarch64.tar.gz"
      sha256 "0d05c59067f5cb3731b65d5d4047ae13414de04cd9d7446ab50978dc50280aa7"
    else
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.0/vastlint-macos-x86_64.tar.gz"
      sha256 "34e3e00cfa4d5f507c72ed2ffe4186a3ad219714794ffdf59a0ae099ed285867"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.0/vastlint-linux-aarch64.tar.gz"
      sha256 "0f826af83b1b13d13e5312388d4dc2cd8d567d068f7d50d22c12dc633b00844e"
    else
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.0/vastlint-linux-x86_64.tar.gz"
      sha256 "cfea450ad163ad4b4698bf9e49a522de91f5cc55fa82a57774133ecb477e2574"
    end
  end

  def install
    bin.install "vastlint"
  end

  test do
    # Minimal valid VAST 2.0. Named values rather than placeholders: the quality
    # rules flag "Test" as an AdSystem, and a Linear with no quartile trackers
    # is a warning, so the old sample printed findings and never matched.
    (testpath/"test.xml").write <<~XML
      <VAST version="2.0">
        <Ad>
          <InLine>
            <AdSystem version="1.0">ExampleAdServer</AdSystem>
            <AdTitle>Acme Spring Sale 30s</AdTitle>
            <Impression><![CDATA[https://example.com/pixel]]></Impression>
            <Creatives>
              <Creative>
                <Linear>
                  <Duration>00:00:30</Duration>
                  <TrackingEvents>
                    <Tracking event="start"><![CDATA[https://example.com/start]]></Tracking>
                    <Tracking event="firstQuartile"><![CDATA[https://example.com/q1]]></Tracking>
                    <Tracking event="midpoint"><![CDATA[https://example.com/q2]]></Tracking>
                    <Tracking event="thirdQuartile"><![CDATA[https://example.com/q3]]></Tracking>
                    <Tracking event="complete"><![CDATA[https://example.com/complete]]></Tracking>
                  </TrackingEvents>
                  <MediaFiles>
                    <MediaFile delivery="progressive" type="video/mp4" width="640" height="480">
                      <![CDATA[https://example.com/video.mp4]]>
                    </MediaFile>
                  </MediaFiles>
                </Linear>
              </Creative>
            </Creatives>
          </InLine>
        </Ad>
      </VAST>
    XML
    assert_match "no issues", shell_output("#{bin}/vastlint check #{testpath}/test.xml")
    assert_match version.to_s, shell_output("#{bin}/vastlint --version")
  end
end
