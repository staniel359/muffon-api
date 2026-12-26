module AmazonMusic
  module Utils
    class RequestQueryHashes
      class Links < AmazonMusic::Base
        EXPO_LINK_REGEXP = %r{
          ["'(]
          (
            (?:https?:)?[^"'()\s]*?
            _expo/static/js/web/
            [\w.\-/\[\]()+@~%$]+?\.js
          )
          (?=["'),?\#\s])
        }x
        HASHED_LINK_REGEXP = /
          ["'`]
          ([\w.\-\[\]()+@~%$]+-[0-9a-f]{32}\.js)
          ["'`]
        /x
        WEBPACK_CHUNKS_REGEXP =
          /\{(\d+:"[0-9a-f]{8,}"(?:,\d+:"[0-9a-f]{8,}")+)\}/
        WEBPACK_CHUNK_REGEXP = /(\d+):"([0-9a-f]+)"/
        SCRIPT_SOURCE_REGEXP =
          /<script\b[^>]*\bsrc\s*=\s*["']([^"']+)["']/i
        SCRIPT_FILE_REGEXP = /\.js(\?|\z)/
        ABSOLUTE_LINK_REGEXP = %r{\A(https?:)?//}
        UNSAFE_CHARACTERS_REGEXP = /[\[\]{}|^`\s]/
        EXPO_PATH = '/_expo/'.freeze

        def call
          check_args

          data
        rescue URI::Error
          []
        end

        private

        def required_args
          %i[
            base_url
            text
          ]
        end

        def data
          (references_links + webpack_links).uniq
        end

        def references_links
          references.uniq.map do |reference|
            absolute_link(
              reference: reference.strip
            )
          end
        end

        def references
          expo_references +
            (html? ? script_references : hashed_references)
        end

        def html?
          !!@args[:is_html]
        end

        def expo_references
          text.scan(EXPO_LINK_REGEXP).flatten
        end

        def script_references
          text.scan(SCRIPT_SOURCE_REGEXP).flatten.select do |source|
            source.match?(SCRIPT_FILE_REGEXP) ||
              source.include?('_expo')
          end
        end

        def hashed_references
          text.scan(HASHED_LINK_REGEXP).flatten
        end

        def webpack_links
          return [] if html?

          text.scan(WEBPACK_CHUNKS_REGEXP).flatten.flat_map do |chunks|
            chunks_links(
              chunks:
            )
          end
        end

        def chunks_links(
          chunks:
        )
          chunks.scan(WEBPACK_CHUNK_REGEXP).map do |chunk_id, chunk_hash|
            safe_link(
              link: "#{base_directory}#{chunk_id}.#{chunk_hash}.js"
            )
          end
        end

        def base_directory
          base_url.sub(%r{[^/]*\z}, '')
        end

        def absolute_link(
          reference:
        )
          if expo_root_reference?(reference:)
            return safe_link(
              link:
                base_url[0...base_url.index(EXPO_PATH)] +
                reference[reference.index(EXPO_PATH)..]
            )
          end

          safe_uri(link: base_url)
            .merge(safe_uri(link: reference))
            .to_s
        end

        def expo_root_reference?(
          reference:
        )
          !reference.match?(ABSOLUTE_LINK_REGEXP) &&
            reference.start_with?('/') &&
            reference.include?(EXPO_PATH) &&
            base_url.include?(EXPO_PATH)
        end

        def safe_uri(
          link:
        )
          URI.parse(
            safe_link(
              link:
            )
          )
        end

        def safe_link(
          link:
        )
          link.gsub(UNSAFE_CHARACTERS_REGEXP) do |character|
            format('%%%02X', character.ord)
          end
        end

        def base_url
          @args[:base_url]
        end

        def text
          @args[:text]
        end
      end
    end
  end
end
