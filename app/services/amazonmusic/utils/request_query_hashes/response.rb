module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Response < AmazonMusic::Base
        def call
          check_args

          data
        end

        private

        def required_args
          %i[
            url
          ]
        end

        def data
          raw_response
            .body
            .to_s
            .dup
            .force_encoding(
              Encoding::UTF_8
            )
            .scrub
        end

        def raw_response
          Muffon::Request.call(
            url: @args[:url],
            method: 'GET',
            headers: @args[:headers] || {},
            response_type: 'raw'
          )
        end
      end
    end
  end
end
