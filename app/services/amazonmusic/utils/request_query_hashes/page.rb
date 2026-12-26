module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Page < AmazonMusic::Base
        ATTEMPTS_COUNT = 8
        MAXIMUM_WAIT_SECONDS = 5
        HEADERS_DATA = {
          'Accept' =>
            'text/html,application/xhtml+xml,application/xml;q=0.9,' \
            'image/avif,image/webp,*/*;q=0.8',
          'Accept-Language' => 'en-GB,en;q=0.9',
          'Sec-Fetch-Dest' => 'document',
          'Sec-Fetch-Mode' => 'navigate',
          'Sec-Fetch-Site' => 'none',
          'Sec-Fetch-User' => '?1',
          'Upgrade-Insecure-Requests' => '1'
        }.freeze
        NEW_PLAYER_REGEXP = %r{web-hornet|_expo/static}

        def call
          data
        end

        private

        def data
          ATTEMPTS_COUNT.times do |attempt_index|
            page_text = response_text

            return page_text if page_text.match?(NEW_PLAYER_REGEXP)

            sleep(
              wait_seconds(
                attempt_index:
              )
            )
          end

          raise not_found_error
        end

        def response_text
          AmazonMusic::Utils::RequestQueryHashes::Response.call(
            url: page_url,
            headers: HEADERS_DATA
          )
        end

        def page_url
          @args[:page_url] || "#{WEB_BASE_URL}/"
        end

        def wait_seconds(
          attempt_index:
        )
          [
            attempt_index + 1,
            MAXIMUM_WAIT_SECONDS
          ].min
        end
      end
    end
  end
end
