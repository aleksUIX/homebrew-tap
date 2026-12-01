class Vastlint < Formula
  desc "VAST XML validator — checks ad tags against IAB VAST 2.0 through 4.4"
  homepage "https://vastlint.org"
  license "Apache-2.0"
  version "0.19.3"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.3/vastlint-macos-aarch64.tar.gz"
      sha256 "e90f8ef3c52691bdfe6d8310c0df88b92325520899d0b5d21b92929968e18d10"
    else
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.3/vastlint-macos-x86_64.tar.gz"
      sha256 "266c0605d7c68867532e891a66a73b880e8618ceb4ce24e9512a4bcf509bc0de"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.3/vastlint-linux-aarch64.tar.gz"
      sha256 "0adcd84f634726caeec02ae7d8fe525c5189800542610fe442e3c74fcc1cdfa4"
    else
      url "https://github.com/aleksUIX/vastlint-tools/releases/download/cli-v0.19.3/vastlint-linux-x86_64.tar.gz"
      sha256 "6dc5bb7708c619a02b87e77103f0a9301e2f2fd5d109cf6313f7ca11ab7a0ac6"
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
